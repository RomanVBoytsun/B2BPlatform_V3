#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[^@\s]+@[^@\s]+$')]
    [string]$Target,

    [ValidateSet('Preflight', 'Host', 'Storage', 'Docker', 'Deploy', 'Start', 'Postgres', 'RabbitMQ', 'Keycloak', 'Caddy', 'Jaeger', 'OtelCollector', 'ZabbixServer', 'ZabbixWeb', 'Monitoring', 'Search', 'ApplicationNetwork', 'Application', 'NodeMap', 'Verify', 'SpaVerify')]
    [string]$Stage = 'Preflight',

    [ValidateRange(1, 65535)]
    [int]$Port = 22,

    [string]$AdminCidr,
    [string]$WebAllowedCidr,
    [switch]$EnablePublicWeb,

    [string]$DataDevice,
    [switch]$ConfirmDataDiskErase,
    [switch]$ConfirmPostgresRecoveryReady,
    [switch]$ConfirmMaintenanceWindow,

    [string]$SiteAddress,
    [string]$KeycloakHostname,
    [string]$AdminAllowedCidrs,

    [ValidateSet('api-gateway', 'bff', 'control-plane-api', 'tenant-domain-api', 'audit-projection')]
    [string]$ApplicationService,

    [string]$RepositoryRoot,
    [string]$EvidenceDirectory = '.\prototype-evidence',
    [string]$GateApprovalFile,
    [string]$DeploymentId,
    [string]$ConfigurationRevision,
    [switch]$ValidateGateOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function ConvertTo-BashLiteral {
    param([Parameter(Mandatory)][string]$Value)
    return "'" + $Value.Replace("'", "'\''") + "'"
}

function Invoke-RemoteBash {
    param([Parameter(Mandatory)][string]$Body)

    $ssh = Get-Command 'ssh.exe' -ErrorAction SilentlyContinue
    $scp = Get-Command 'scp.exe' -ErrorAction SilentlyContinue
    if (-not $ssh -or -not $scp) {
        throw 'Windows OpenSSH Client (ssh.exe and scp.exe) is required.'
    }

    $name = 'b2bprototype-' + [guid]::NewGuid().ToString('N') + '.sh'
    $localFile = Join-Path $env:TEMP $name
    $remoteFile = '/tmp/' + $name

    try {
        [System.IO.File]::WriteAllText($localFile, $Body, [System.Text.UTF8Encoding]::new($false))
        & $scp.Source -P $Port -o StrictHostKeyChecking=yes $localFile ($Target + ':' + $remoteFile)
        if ($LASTEXITCODE -ne 0) {
            throw "SCP upload failed with exit code $LASTEXITCODE. Check SSH access and host key."
        }

        $remoteCommand = 'sudo -v && sudo bash ' + $remoteFile + '; rc=$?; sudo rm -f ' + $remoteFile + ' >/dev/null 2>&1 || true; exit $rc'
        $output = & $ssh.Source -p $Port -tt -o StrictHostKeyChecking=yes $Target $remoteCommand 2>&1
        $exitCode = $LASTEXITCODE

        foreach ($line in $output) { Write-Host $line }
        if ($exitCode -ne 0) {
            $failureText = $output -join [Environment]::NewLine
            Save-Evidence -Content $failureText -Name ("failed-" + $Stage.ToLowerInvariant())
            throw "Remote stage '$Stage' failed with exit code $exitCode. Failure evidence was saved under '$EvidenceDirectory'."
        }
        return ($output -join [Environment]::NewLine)
    }
    finally {
        if (Test-Path -LiteralPath $localFile) {
            Remove-Item -LiteralPath $localFile -Force
        }
    }
}

function Save-Evidence {
    param([string]$Content, [string]$Name)
    $directory = [System.IO.Path]::GetFullPath($EvidenceDirectory)
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    $file = Join-Path $directory ($Name + '-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
    [System.IO.File]::WriteAllText($file, $Content, [System.Text.UTF8Encoding]::new($false))
    Write-Host "Evidence saved: $file"
}

function Get-RepositoryRoot {
    if ($RepositoryRoot) { return (Resolve-Path -LiteralPath $RepositoryRoot).Path }
    $path = $PSScriptRoot
    for ($i = 0; $i -lt 3; $i++) { $path = Split-Path -Parent $path }
    return (Resolve-Path -LiteralPath $path).Path
}

function Publish-PrototypePackage {
    $source = Join-Path (Get-RepositoryRoot) 'deploy\prototype'
    if (-not (Test-Path -LiteralPath (Join-Path $source 'compose.yaml'))) {
        throw "Prototype package not found at '$source'. Pass -RepositoryRoot pointing to the repository root."
    }

    $stageDirectory = Join-Path $env:TEMP ('b2bprototype-package-' + [guid]::NewGuid().ToString('N'))
    $archive = $stageDirectory + '.zip'
    $remoteArchive = '/tmp/b2bprototype-package-' + [guid]::NewGuid().ToString('N') + '.zip'

    try {
        New-Item -ItemType Directory -Path $stageDirectory -Force | Out-Null
        foreach ($item in Get-ChildItem -LiteralPath $source -Force -Recurse) {
            $relative = $item.FullName.Substring($source.Length).TrimStart('\', '/')
            $segments = $relative -split '[\\/]'
            if ($segments -contains '.git' -or $segments -contains 'secrets' -or
                $segments -contains 'node_modules' -or $segments -contains 'bin' -or
                $segments -contains 'obj') { continue }

            if (-not $item.PSIsContainer) {
                if ($item.Name -eq '.env' -or $item.Name -eq 'compose.application.yaml' -or
                    $item.Name -match '\.secret$') { continue }

                $destination = Join-Path $stageDirectory $relative
                New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
                Copy-Item -LiteralPath $item.FullName -Destination $destination -Force
            }
        }

        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::CreateFromDirectory(
            $stageDirectory, $archive, [System.IO.Compression.CompressionLevel]::Optimal, $false
        )

        $scp = Get-Command 'scp.exe' -ErrorAction SilentlyContinue
        if (-not $scp) { throw 'Windows OpenSSH Client (scp.exe) is required.' }
        & $scp.Source -P $Port -o StrictHostKeyChecking=yes $archive ($Target + ':' + $remoteArchive)
        if ($LASTEXITCODE -ne 0) { throw "SCP upload failed with exit code $LASTEXITCODE." }
        return $remoteArchive
    }
    finally {
        if (Test-Path -LiteralPath $stageDirectory) { Remove-Item -LiteralPath $stageDirectory -Recurse -Force }
        if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive -Force }
    }
}

function Assert-PrerequisiteGate {
    # Local human approval receipt is a guardrail, not a cryptographic signature.
    # The reviewer must validate actual evidence separately. Never store secrets here.
    if ($WhatIfPreference) { return }
    $required = @()
    switch ($Stage) {
        'Host'               { $required = @('G-P0') }
        'Storage'            { $required = @('G-P1') }
        'Docker'             { $required = @('G-P2') }
        'Deploy'             { $required = @('G-P3') }
        'Postgres'           { $required = @('G-P4') }
        'RabbitMQ'           { $required = @('G-PG') }
        'Keycloak'           { $required = @('G-RMQ') }
        'Caddy'              { $required = @('G-IAM') }
        'Jaeger'             { $required = @('G-EDGE') }
        'OtelCollector'      { $required = @('G-JAEGER') }
        'ZabbixServer'       { $required = @('G-P5') }
        'ZabbixWeb'          { $required = @('G-ZBX-SERVER') }
        'Search'             { $required = @('G-P5') }
        'ApplicationNetwork' { $required = @('G-P6') }
        'Application' {
            switch ($ApplicationService) {
                'control-plane-api' { $required = @('G-P7-NET') }
                'tenant-domain-api' { $required = @('G-CP-BOOT') }
                'bff'               { $required = @('G-TD-BOOT') }
                'api-gateway'       { $required = @('G-BFF-BOOT') }
                'audit-projection'  { $required = @('G-P7-NET', 'G-RMQ', 'G-SEARCH') }
                default             { throw 'Select an approved -ApplicationService before checking its gate.' }
            }
        }
    }
    if ($required.Count -eq 0) { return }  # Preflight, NodeMap, Verify, SpaVerify and rejected bulk stages
    if ([string]::IsNullOrWhiteSpace($GateApprovalFile)) {
        throw "Stage '$Stage' requires -GateApprovalFile with reviewed PASS receipt(s): $($required -join ', '). No automatic approval."
    }
    if ([string]::IsNullOrWhiteSpace($DeploymentId) -or [string]::IsNullOrWhiteSpace($ConfigurationRevision)) {
        throw 'Changing stages require DeploymentId and ConfigurationRevision.'
    }
    if ($DeploymentId -notmatch '^[A-Za-z0-9._-]{8,128}$' -or $ConfigurationRevision -notmatch '^[A-Za-z0-9._:-]{8,128}$') {
        throw 'Invalid deployment ID or configuration revision syntax.'
    }
    $approvalPath = (Resolve-Path -LiteralPath $GateApprovalFile -ErrorAction Stop).Path
    $approvals = Get-Content -LiteralPath $approvalPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -eq $approvals -or $null -eq $approvals.records) {
        throw 'Gate approval JSON must contain a records array. See the stage gate register.'
    }
    $nowUtc = [DateTimeOffset]::UtcNow
    foreach ($gateId in $required) {
        $matching = @($approvals.records | Where-Object {
            $receipt = $_
            $start = [DateTimeOffset]::MinValue
            $end = [DateTimeOffset]::MinValue
            if ($receipt.gate_id -ne $gateId -or $receipt.target -ne $Target -or
                $receipt.deployment_id -cne $DeploymentId -or
                $receipt.configuration_revision -cne $ConfigurationRevision -or
                $receipt.status -ne 'PASS' -or $receipt.decision -ne 'ALLOW' -or
                [string]::IsNullOrWhiteSpace([string]$receipt.reviewer) -or
                [string]::IsNullOrWhiteSpace([string]$receipt.evidence_ref) -or
                [string]::IsNullOrWhiteSpace([string]$receipt.reviewed_at_utc) -or
                [string]::IsNullOrWhiteSpace([string]$receipt.valid_until_utc)) { return }
            if (-not [DateTimeOffset]::TryParse([string]$receipt.reviewed_at_utc, [ref]$start)) { return }
            if (-not [DateTimeOffset]::TryParse([string]$receipt.valid_until_utc, [ref]$end)) { return }
            if ($start -gt $nowUtc -or $end -le $nowUtc -or $end -le $start) { return }
            $receipt
        })
        if ($matching.Count -lt 1) {
            throw "BLOCKED: no reviewed PASS/ALLOW receipt for $gateId and target '$Target' in '$approvalPath'."
        }
    }
    Write-Host "Prerequisite gate receipt(s) found: $($required -join ', '). These attestations do not replace evidence review."
}

Assert-PrerequisiteGate
if ($ValidateGateOnly) { Write-Host 'Gate validation only: no remote commands executed.'; return }

$remoteBody = $null

switch ($Stage) {
    'Preflight' {
        $remoteBody = @'
set -Eeuo pipefail
FAIL=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAIL=1; }
review() { echo "REVIEW: $1"; }

echo "=== OS ==="
. /etc/os-release
echo "OS: $PRETTY_NAME"
if [[ "$ID" == "ubuntu" && "$VERSION_ID" == "24.04" ]]; then
  pass "Ubuntu Server 24.04 LTS"
else
  fail "Expected Ubuntu Server 24.04 LTS"
fi

echo "=== CPU ==="
CPU_COUNT="$(nproc)"
echo "vCPU: $CPU_COUNT"
if [[ "$CPU_COUNT" -eq 4 ]]; then
  pass "VM has the target 4 vCPU"
else
  fail "Expected 4 vCPU; found $CPU_COUNT"
fi

echo "=== MEMORY ==="
MEM_KIB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
MEM_GIB="$(awk -v k="$MEM_KIB" 'BEGIN {printf "%.2f", k/1024/1024}')"
echo "RAM: $MEM_GIB GiB"
if [[ "$MEM_KIB" -ge 15728640 ]]; then
  pass "RAM is at least 15 GiB (16 GiB target with reporting tolerance)"
else
  fail "RAM is below 15 GiB; target profile is 16 GiB"
fi

echo "=== ROOT DISK ==="
ROOT_SOURCE="$(findmnt -n -o SOURCE /)"
echo "Root filesystem source: $ROOT_SOURCE"
ROOT_DISKS="$(lsblk -s -n -o NAME,TYPE "$ROOT_SOURCE" 2>/dev/null | awk '$2 == "disk" {print $1}' || true)"
if [[ -n "$ROOT_DISKS" ]]; then
  while read -r disk; do
    [[ -n "$disk" ]] || continue
    lsblk -dn -o NAME,SIZE,TYPE,ROTA,MODEL,SERIAL "/dev/$disk"
    ROOT_BYTES="$(lsblk -dn -b -o SIZE "/dev/$disk" | tr -d ' ')"
    if [[ "$ROOT_BYTES" -ge 37580963840 ]]; then
      pass "System disk /dev/$disk is at least 35 GiB (40 GB target)"
    else
      fail "System disk /dev/$disk is below 35 GiB; target profile is 40 GB"
    fi
  done <<< "$ROOT_DISKS"
else
  review "Could not map root filesystem to a physical/virtual disk automatically; inspect lsblk output and hypervisor"
fi

echo "=== DATA DISK CANDIDATES ==="
DATA_DISK_COUNT=0
while read -r disk size rota type; do
  [[ "$type" == "disk" ]] || continue
  if printf '%s\n' "$ROOT_DISKS" | grep -Fxq "$disk"; then
    continue
  fi
  DATA_DISK_COUNT=$((DATA_DISK_COUNT + 1))
  echo "Candidate: /dev/$disk size_bytes=$size rota=$rota"
  lsblk -dn -o NAME,SIZE,TYPE,ROTA,MODEL,SERIAL "/dev/$disk"
  if [[ "$size" -ge 150323855360 ]]; then
    pass "Separate data disk /dev/$disk is at least 140 GiB (150 GB target)"
  else
    fail "Separate disk /dev/$disk is smaller than 140 GiB"
  fi
  if [[ "$rota" == "0" ]]; then
    pass "Kernel reports /dev/$disk as non-rotational"
  else
    review "Kernel reports /dev/$disk as rotational or cannot confirm SSD; verify media type in hypervisor"
  fi
done < <(lsblk -dnbo NAME,SIZE,ROTA,TYPE)

if [[ "$DATA_DISK_COUNT" -eq 0 ]]; then
  fail "No separate data disk detected; attach the data SSD before proceeding"
elif [[ "$DATA_DISK_COUNT" -gt 1 ]]; then
  review "More than one separate disk detected; explicitly select the intended data disk in the deployment record"
fi

echo "=== FILESYSTEMS ==="
df -hT
echo "=== BLOCK DEVICES ==="
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,UUID,MOUNTPOINTS,MODEL,SERIAL,ROTA
echo "=== NETWORK ==="
ip -brief address
ip route
if ip route show default | grep -q '^default'; then
  pass "Default route exists"
else
  fail "No default route is configured"
fi
if [[ -s /etc/resolv.conf ]] && grep -Eq '^[[:space:]]*nameserver[[:space:]]' /etc/resolv.conf; then
  pass "DNS resolver is configured"
else
  fail "No DNS nameserver is configured"
fi

echo "=== TIME ==="
timedatectl status
NTP_SYNC="$(timedatectl show -p NTPSynchronized --value 2>/dev/null || true)"
if [[ "$NTP_SYNC" == "yes" ]]; then
  pass "System clock is synchronized"
else
  fail "System clock is not synchronized; configure NTP/chrony before proceeding"
fi

echo "=== SSH / PRIVILEGES ==="
echo "SSH connection and sudo validation completed by the runner."
echo "SSH host key checking is enabled (StrictHostKeyChecking=yes)."
pass "SSH host key was accepted and sudo is available"

echo "=== REBOOT REQUIRED ==="
if [[ -f /var/run/reboot-required ]]; then
  cat /var/run/reboot-required
  review "OS reports that a reboot is required"
else
  echo "no"
fi

if [[ "$FAIL" -eq 0 ]]; then
  echo "PREFLIGHT_GATE=PASS"
else
  echo "PREFLIGHT_GATE=FAIL"
fi
echo "PREFLIGHT_COMPLETE=YES"
'@
        $result = Invoke-RemoteBash -Body $remoteBody
        Save-Evidence -Content $result -Name 'preflight'
        if ($result -match 'PREFLIGHT_GATE=FAIL') {
            throw "P0 preflight checks failed. Evidence was saved under '$EvidenceDirectory'. Do not proceed to P1."
        }
        break
    }

    'Host' {
        if (-not $AdminCidr -or $AdminCidr -notmatch '^[0-9A-Fa-f:.]+/\d{1,3}$') {
            throw 'For -Stage Host, provide -AdminCidr in CIDR notation (for example 203.0.113.10/32 or 10.20.0.0/16).'
        }
        if ($EnablePublicWeb -and $WebAllowedCidr) { throw 'Use either -EnablePublicWeb or -WebAllowedCidr, not both.' }
        if ($WebAllowedCidr -and $WebAllowedCidr -notmatch '^[0-9A-Fa-f:.]+/\d{1,3}$') {
            throw 'WebAllowedCidr must be a valid-looking CIDR value.'
        }

        $webMode = if ($EnablePublicWeb) { 'public' } elseif ($WebAllowedCidr) { 'cidr' } else { 'none' }
        $webCidrValue = if ($WebAllowedCidr) { $WebAllowedCidr } else { '127.0.0.1/32' }
        $remoteBody = @'
set -Eeuo pipefail
ADMIN_CIDR=__ADMIN_CIDR__
SSH_PORT=__SSH_PORT__
WEB_MODE=__WEB_MODE__
WEB_CIDR=__WEB_CIDR__

. /etc/os-release
if [[ "$ID" != "ubuntu" || "$VERSION_ID" != "24.04" ]]; then
  echo "Expected Ubuntu Server 24.04 LTS; found $PRETTY_NAME" >&2
  exit 20
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get full-upgrade -y
apt-get install -y ca-certificates curl gnupg jq unzip openssl ufw fail2ban unattended-upgrades chrony rsync parted e2fsprogs python3
systemctl enable --now chrony
systemctl enable --now fail2ban

ufw default deny incoming
ufw default allow outgoing
ufw allow from "$ADMIN_CIDR" to any port "$SSH_PORT" proto tcp
if [[ "$WEB_MODE" == "public" ]]; then
  ufw allow 80/tcp
  ufw allow 443/tcp
  ufw allow 443/udp
elif [[ "$WEB_MODE" == "cidr" ]]; then
  ufw allow from "$WEB_CIDR" to any port 80 proto tcp
  ufw allow from "$WEB_CIDR" to any port 443 proto tcp
  ufw allow from "$WEB_CIDR" to any port 443 proto udp
fi

ufw --force enable
echo "=== FIREWALL RULES (review existing rules too) ==="
ufw status numbered
echo "=== TIME SYNC ==="
timedatectl status
chronyc tracking || true
echo "=== FAIL2BAN ==="
fail2ban-client status || true
echo "=== REBOOT REQUIRED ==="
if [[ -f /var/run/reboot-required ]]; then cat /var/run/reboot-required; else echo "no"; fi
echo "Host preparation complete. Do not close this SSH session until a second SSH login is verified."
'@
        $remoteBody = $remoteBody.Replace('__ADMIN_CIDR__', (ConvertTo-BashLiteral $AdminCidr))
        $remoteBody = $remoteBody.Replace('__SSH_PORT__', [string]$Port)
        $remoteBody = $remoteBody.Replace('__WEB_MODE__', (ConvertTo-BashLiteral $webMode))
        $remoteBody = $remoteBody.Replace('__WEB_CIDR__', (ConvertTo-BashLiteral $webCidrValue))

        if ($PSCmdlet.ShouldProcess($Target, 'Update Ubuntu, configure chrony/fail2ban and apply UFW rules')) {
            Invoke-RemoteBash -Body $remoteBody | Out-Null
        }
        break
    }

    'Storage' {
        if (-not $DataDevice -or $DataDevice -notmatch '^/dev/[A-Za-z0-9/_-]+$') {
            throw 'For -Stage Storage, provide a whole-disk device such as /dev/sdb or /dev/nvme1n1.'
        }
        if (-not $ConfirmDataDiskErase) {
            throw 'Storage initialization requires -ConfirmDataDiskErase. The selected disk must contain no needed data.'
        }

        $remoteBody = @'
set -Eeuo pipefail
DATA_DEVICE=__DATA_DEVICE__
MOUNT_POINT=/srv/b2bplatform
LABEL=B2B_DATA

[[ -b "$DATA_DEVICE" ]] || { echo "Not a block device: $DATA_DEVICE" >&2; exit 30; }
[[ "$(lsblk -dn -o TYPE "$DATA_DEVICE")" == "disk" ]] || { echo "Select a whole disk, not a partition." >&2; exit 31; }

ROOT_SOURCE="$(findmnt -n -o SOURCE /)"
if lsblk -s -nrpo NAME "$ROOT_SOURCE" 2>/dev/null | grep -Fxq "$DATA_DEVICE"; then
  echo "Refusing to format a disk that backs the root filesystem." >&2
  exit 32
fi

mkdir -p "$MOUNT_POINT"
if findmnt -rn "$MOUNT_POINT" >/dev/null 2>&1; then
  CURRENT_SOURCE="$(findmnt -n -o SOURCE "$MOUNT_POINT")"
  CURRENT_LABEL="$(lsblk -no LABEL "$CURRENT_SOURCE" 2>/dev/null | head -n1 | xargs || true)"
  [[ "$CURRENT_LABEL" == "$LABEL" ]] || { echo "$MOUNT_POINT is already mounted from an unexpected source: $CURRENT_SOURCE" >&2; exit 33; }
  PARTITION="$CURRENT_SOURCE"
else
  PARTITION="$(lsblk -nrpo NAME,LABEL "$DATA_DEVICE" | awk -v label="$LABEL" '$2 == label {print $1; exit}')"
  if [[ -z "$PARTITION" ]]; then
    CHILDREN="$(lsblk -nrpo NAME "$DATA_DEVICE" | tail -n +2 || true)"
    [[ -z "$CHILDREN" ]] || { echo "Disk already has partitions. Inspect manually; refusing to alter it." >&2; exit 34; }
    SIGNATURES="$(wipefs -n "$DATA_DEVICE" 2>/dev/null | tail -n +2 || true)"
    [[ -z "$SIGNATURES" ]] || { echo "Disk contains filesystem/partition signatures. Inspect manually; refusing to erase it." >&2; exit 35; }
    parted --script "$DATA_DEVICE" mklabel gpt
    parted --script "$DATA_DEVICE" mkpart primary ext4 1MiB 100%
    partprobe "$DATA_DEVICE"
    udevadm settle
    PARTITION="$(lsblk -lnpo NAME "$DATA_DEVICE" | sed -n '2p')"
    [[ -n "$PARTITION" ]] || { echo "Could not detect the newly created partition." >&2; exit 36; }
    mkfs.ext4 -F -L "$LABEL" "$PARTITION"
  fi
fi

UUID="$(blkid -s UUID -o value "$PARTITION")"
[[ -n "$UUID" ]] || { echo "Partition UUID is missing." >&2; exit 37; }
if grep -qE "^[[:space:]]*UUID=$UUID[[:space:]]" /etc/fstab; then
  :
elif grep -qE "^[^#].*[[:space:]]$MOUNT_POINT[[:space:]]" /etc/fstab; then
  echo "An /etc/fstab entry already exists for $MOUNT_POINT with a different source. Review manually." >&2
  exit 38
else
  printf 'UUID=%s %s ext4 defaults,noatime 0 2\n' "$UUID" "$MOUNT_POINT" >> /etc/fstab
fi

mount "$MOUNT_POINT" 2>/dev/null || mount -a
findmnt "$MOUNT_POINT"
df -hT "$MOUNT_POINT"
mkdir -p /opt/b2bplatform/compose /opt/b2bplatform/deploy
mkdir -p /etc/b2bplatform/secrets
mkdir -p /srv/b2bplatform/{docker,postgres,rabbitmq,documents,audit,opensearch,zabbix,jaeger,backups-staging}
chmod 700 /etc/b2bplatform /etc/b2bplatform/secrets
echo "Storage stage complete. Reboot and verify mount persistence before proceeding."
'@
        $remoteBody = $remoteBody.Replace('__DATA_DEVICE__', (ConvertTo-BashLiteral $DataDevice))
        if ($PSCmdlet.ShouldProcess("$Target / $DataDevice", 'Create GPT/ext4 filesystem and mount at /srv/b2bplatform')) {
            Invoke-RemoteBash -Body $remoteBody | Out-Null
        }
        break
    }

    'Docker' {
        $remoteBody = @'
set -Eeuo pipefail
DATA_ROOT=/srv/b2bplatform/docker
findmnt -rn /srv/b2bplatform >/dev/null || { echo "Data disk is not mounted at /srv/b2bplatform." >&2; exit 40; }

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg
ARCH="$(dpkg --print-architecture)"
cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: noble
Components: stable
Architectures: $ARCH
Signed-By: /etc/apt/keyrings/docker.gpg
EOF

apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
CURRENT_ROOT="$(docker info --format '{{.DockerRootDir}}')"
mkdir -p "$DATA_ROOT"

if [[ "$CURRENT_ROOT" != "$DATA_ROOT" ]]; then
  if find "$DATA_ROOT" -mindepth 1 -print -quit | grep -q .; then
    echo "$DATA_ROOT is not empty but Docker currently uses $CURRENT_ROOT. Refusing to merge unknown data." >&2
    exit 41
  fi
  systemctl stop docker docker.socket containerd
  if [[ -d "$CURRENT_ROOT" ]] && find "$CURRENT_ROOT" -mindepth 1 -print -quit | grep -q .; then
    rsync -aHAX "$CURRENT_ROOT/" "$DATA_ROOT/"
  fi
fi

mkdir -p /etc/docker
if [[ -f /etc/docker/daemon.json ]]; then
  cp -a /etc/docker/daemon.json "/etc/docker/daemon.json.bak.$(date +%Y%m%d%H%M%S)"
fi
python3 - <<'PY'
import json
from pathlib import Path
p = Path("/etc/docker/daemon.json")
try:
    data = json.loads(p.read_text()) if p.exists() else {}
except Exception as exc:
    raise SystemExit(f"Cannot parse existing daemon.json: {exc}")
data["data-root"] = "/srv/b2bplatform/docker"
data.setdefault("log-driver", "local")
opts = data.setdefault("log-opts", {})
opts["max-size"] = "10m"
opts["max-file"] = "3"
tmp = p.with_suffix(".json.tmp")
tmp.write_text(json.dumps(data, indent=2) + "\n")
tmp.replace(p)
PY

mkdir -p /etc/systemd/system/docker.service.d
cat > /etc/systemd/system/docker.service.d/data-disk.conf <<'EOF'
[Unit]
RequiresMountsFor=/srv/b2bplatform
EOF
systemctl daemon-reload
systemctl enable --now containerd docker
systemctl restart docker
ACTUAL_ROOT="$(docker info --format '{{.DockerRootDir}}')"
[[ "$ACTUAL_ROOT" == "$DATA_ROOT" ]] || { echo "Docker data-root mismatch: $ACTUAL_ROOT" >&2; exit 42; }
docker run --rm hello-world
docker compose version
docker version
echo "Docker stage complete. The old Docker data directory was not deleted."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Install Docker Engine/Compose and configure data-root on the data disk')) {
            Invoke-RemoteBash -Body $remoteBody | Out-Null
        }
        break
    }

    'Deploy' {
        foreach ($value in @($SiteAddress, $KeycloakHostname, $AdminAllowedCidrs)) {
            if (-not $value -or $value -match '[\r\n]') {
                throw 'For -Stage Deploy, provide SiteAddress, KeycloakHostname and AdminAllowedCidrs without line breaks.'
            }
        }
        if ($SiteAddress -match '\s' -or $KeycloakHostname -match '\s') {
            throw 'SiteAddress and KeycloakHostname must not contain whitespace.'
        }

        if ($PSCmdlet.ShouldProcess($Target, 'Upload Prototype Compose package, generate server-side secrets and validate configuration')) {
            $remoteArchive = Publish-PrototypePackage
            $remoteBody = @'
set -Eeuo pipefail
PACKAGE=__PACKAGE__
DEST=/opt/b2bplatform/prototype
mkdir -p "$DEST"
unzip -o "$PACKAGE" -d "$DEST" >/dev/null
rm -f "$PACKAGE"
cd "$DEST"

if [[ ! -f .env ]]; then bash scripts/init-env.sh; fi
export B2B_SITE_ADDRESS=__SITE_ADDRESS__
export B2B_KEYCLOAK_HOSTNAME=__KEYCLOAK_HOSTNAME__
export B2B_ADMIN_ALLOWED_CIDRS=__ADMIN_ALLOWED_CIDRS__
python3 - <<'PY'
import os
from pathlib import Path
p = Path(".env")
updates = {
    "SITE_ADDRESS": os.environ["B2B_SITE_ADDRESS"],
    "KEYCLOAK_HOSTNAME": os.environ["B2B_KEYCLOAK_HOSTNAME"],
    "ADMIN_ALLOWED_CIDRS": os.environ["B2B_ADMIN_ALLOWED_CIDRS"],
}
lines = p.read_text().splitlines()
seen = set()
out = []
for line in lines:
    key = line.split("=", 1)[0] if "=" in line else None
    if key in updates:
        out.append(f"{key}={updates[key]}")
        seen.add(key)
    else:
        out.append(line)
for key, value in updates.items():
    if key not in seen:
        out.append(f"{key}={value}")
p.write_text("\n".join(out) + "\n")
PY
chmod 600 .env
chown root:root .env
docker compose config --quiet
docker compose run --rm --no-deps caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
echo "Deployment package staged and validated. No containers were started by this stage."
'@
            $remoteBody = $remoteBody.Replace('__PACKAGE__', (ConvertTo-BashLiteral $remoteArchive))
            $remoteBody = $remoteBody.Replace('__SITE_ADDRESS__', (ConvertTo-BashLiteral $SiteAddress))
            $remoteBody = $remoteBody.Replace('__KEYCLOAK_HOSTNAME__', (ConvertTo-BashLiteral $KeycloakHostname))
            $remoteBody = $remoteBody.Replace('__ADMIN_ALLOWED_CIDRS__', (ConvertTo-BashLiteral $AdminAllowedCidrs))
            Invoke-RemoteBash -Body $remoteBody | Out-Null
        }
        break
    }

    'Start' {
        throw "Bulk startup is disabled. Start one component at a time: Postgres, RabbitMQ, Keycloak, Caddy, Jaeger, OtelCollector, ZabbixServer, ZabbixWeb or Search. Before P7, run ApplicationNetwork as a separate controlled PostgreSQL network update. Complete the component checklist and Gate before continuing."
    }

    'Postgres' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
docker compose pull postgres
docker compose up -d --no-deps postgres

id="$(docker compose ps -q postgres)"
[[ -n "$id" ]] || { echo "PostgreSQL container was not created" >&2; exit 51; }
for i in $(seq 1 60); do
  status="$(docker inspect -f '{{.State.Health.Status}}' "$id")"
  [[ "$status" == "healthy" ]] && break
  [[ "$status" == "unhealthy" || "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=100 postgres >&2; exit 52; }
  sleep 5
done
[[ "$status" == "healthy" ]] || { docker compose logs --tail=100 postgres >&2; echo "PostgreSQL health timeout" >&2; exit 53; }

db_count="$(docker compose exec -T postgres psql -U postgres -d postgres -Atc "SELECT count(*) FROM pg_database WHERE datname IN ('b2b_owner','b2b_tenant_demo','keycloak','zabbix');")"
role_count="$(docker compose exec -T postgres psql -U postgres -d postgres -Atc "SELECT count(*) FROM pg_roles WHERE rolname IN ('b2b_owner','b2b_tenant_demo','keycloak','zabbix') AND rolcanlogin = true AND rolsuper = false;")"
owner_mismatch_count="$(docker compose exec -T postgres psql -U postgres -d postgres -Atc "SELECT count(*) FROM pg_database d JOIN (VALUES ('b2b_owner','b2b_owner'),('b2b_tenant_demo','b2b_tenant_demo'),('keycloak','keycloak'),('zabbix','zabbix')) AS expected(db_name, owner_name) ON d.datname = expected.db_name WHERE pg_get_userbyid(d.datdba) <> expected.owner_name;")"
echo "Expected infrastructure databases found: $db_count / 4"
echo "Expected non-superuser login roles found: $role_count / 4"
echo "Database owner mismatches: $owner_mismatch_count"
[[ "$db_count" == "4" ]] || { echo "Required databases are missing; inspect init logs and existing volume state." >&2; exit 54; }
[[ "$role_count" == "4" ]] || { echo "Required login roles are missing or incorrectly privileged." >&2; exit 55; }
[[ "$owner_mismatch_count" == "0" ]] || { echo "One or more infrastructure database owners do not match the expected role." >&2; exit 57; }

ports="$(docker port "$id" 5432/tcp || true)"
if [[ -n "$ports" ]]; then
  echo "PostgreSQL host port must not be published: $ports" >&2
  exit 56
fi

docker compose exec -T postgres psql -U postgres -d postgres -c "SELECT datname, pg_get_userbyid(datdba) AS owner FROM pg_database WHERE datname IN ('b2b_owner','b2b_tenant_demo','keycloak','zabbix') ORDER BY datname;"
docker compose logs --tail=60 postgres
echo "POSTGRES_STAGE=PASS"
echo "NOTE: b2b_tenant_demo is one fixture only. Two-tenant isolation, migrations, drift and restore tests remain P7/TR/PoC scope."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only PostgreSQL')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'postgres'
        }
        break
    }

    'RabbitMQ' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
docker compose pull rabbitmq
docker compose up -d --no-deps rabbitmq

id="$(docker compose ps -q rabbitmq)"
[[ -n "$id" ]] || { echo "RabbitMQ container was not created" >&2; exit 61; }
for i in $(seq 1 60); do
  status="$(docker inspect -f '{{.State.Health.Status}}' "$id")"
  [[ "$status" == "healthy" ]] && break
  [[ "$status" == "unhealthy" || "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=100 rabbitmq >&2; exit 62; }
  sleep 5
done
[[ "$status" == "healthy" ]] || { docker compose logs --tail=100 rabbitmq >&2; echo "RabbitMQ health timeout" >&2; exit 63; }

docker compose exec -T rabbitmq rabbitmqctl list_vhosts name
docker compose exec -T rabbitmq rabbitmqctl list_users
docker compose exec -T rabbitmq rabbitmqctl list_permissions -p /b2bplatform

docker compose exec -T rabbitmq rabbitmqctl list_vhosts name | grep -Fxq /b2bplatform || { echo "Required B2BPlatform vhost is missing" >&2; exit 64; }
management_port="$(docker port "$id" 15672/tcp || true)"
[[ "$management_port" == 127.0.0.1:* ]] || { echo "RabbitMQ Management must bind to loopback only; got '$management_port'" >&2; exit 65; }
amqp_port="$(docker port "$id" 5672/tcp || true)"
[[ -z "$amqp_port" ]] || { echo "AMQP port must not be published on host: $amqp_port" >&2; exit 66; }

docker compose logs --tail=60 rabbitmq
echo "RABBITMQ_STAGE=PASS"
echo "LIMITATION: service-specific accounts/permissions, exchanges, durable queues, DLQ, retries and idempotency are not provisioned by the base Compose scaffold; do not mark AS-01...AS-28 PASS."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only RabbitMQ')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'rabbitmq'
        }
        break
    }

    'Keycloak' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
docker compose pull keycloak
docker compose up -d --no-deps keycloak

id="$(docker compose ps -q keycloak)"
[[ -n "$id" ]] || { echo "Keycloak container was not created" >&2; exit 71; }
for i in $(seq 1 90); do
  status="$(docker inspect -f '{{.State.Status}}' "$id")"
  [[ "$status" == "running" ]] && break
  [[ "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=150 keycloak >&2; exit 72; }
  sleep 5
done
[[ "$status" == "running" ]] || { docker compose logs --tail=150 keycloak >&2; echo "Keycloak startup timeout" >&2; exit 73; }

docker compose exec -T postgres psql -U postgres -d postgres -Atc "SELECT datname || ':' || pg_get_userbyid(datdba) FROM pg_database WHERE datname = 'keycloak';"
docker compose exec -T postgres psql -U postgres -d postgres -Atc "SELECT rolname || ':superuser=' || rolsuper FROM pg_roles WHERE rolname = 'keycloak';"
ports="$(docker port "$id" || true)"
[[ -z "$ports" ]] || { echo "Keycloak must not publish direct host ports: $ports" >&2; exit 74; }

docker compose logs --tail=120 keycloak
echo "KEYCLOAK_STAGE=PROCESS_RUNNING"
echo "LIMITATION: confirm HTTP readiness through Caddy in the Caddy stage. OIDC/JWKS, Token Exchange V2, mTLS caller identity and Organizations remain PoC-3/ADR-005 checks."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only Keycloak')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'keycloak'
        }
        break
    }

    'Caddy' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
docker compose run --rm --no-deps caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
docker compose pull caddy
docker compose up -d --no-deps caddy

id="$(docker compose ps -q caddy)"
[[ -n "$id" ]] || { echo "Caddy container was not created" >&2; exit 81; }
status="$(docker inspect -f '{{.State.Status}}' "$id")"
[[ "$status" == "running" ]] || { docker compose logs --tail=100 caddy >&2; exit 82; }

site_address="$(sed -n 's/^SITE_ADDRESS=//p' .env | tail -n 1 | tr -d '"')"
[[ -n "$site_address" ]] || { echo "SITE_ADDRESS is missing from .env" >&2; exit 83; }
scheme="https"
if [[ "$site_address" == http://* ]]; then scheme="http"; fi
site="$(printf '%s' "$site_address" | sed -E 's#^https?://##; s#/.*$##')"
[[ -n "$site" ]] || { echo "Could not parse SITE_ADDRESS host" >&2; exit 83; }
if [[ "$scheme" == "https" ]]; then
  code="$(curl -k -sS -o /dev/null -w '%{http_code}' --resolve "$site:443:127.0.0.1" "$scheme://$site/" || true)"
else
  code="$(curl -sS -o /dev/null -w '%{http_code}' --resolve "$site:80:127.0.0.1" "$scheme://$site/" || true)"
fi
echo "Caddy HTTPS response code for configured host: $code"
[[ "$code" =~ ^(200|301|302|307|308|403|404)$ ]] || { docker compose logs --tail=100 caddy >&2; echo "Caddy HTTPS probe failed" >&2; exit 84; }

docker compose logs --tail=60 caddy
echo "CADDY_STAGE=LOCAL_RESPONSE_ONLY"
echo "LIMITATION: the local HTTPS probe uses curl -k (no certificate validation) and accepts 403/404 status. This is NOT G-EDGE PASS. Validate the real external TLS chain, DNS, route behavior and denied-source access before accepting G-EDGE. /api is not expected to succeed until YARP is deployed in P7."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only Caddy reverse proxy')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'caddy'
        }
        break
    }

    'Jaeger' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
docker compose pull jaeger
docker compose up -d --no-deps jaeger
id="$(docker compose ps -q jaeger)"
[[ -n "$id" ]] || { echo "Jaeger container was not created" >&2; exit 91; }
for i in $(seq 1 30); do
  status="$(docker inspect -f '{{.State.Status}}' "$id")"
  [[ "$status" == "running" ]] && break
  [[ "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=100 jaeger >&2; exit 92; }
  sleep 5
done
[[ "$status" == "running" ]] || { echo "Jaeger startup timeout" >&2; exit 93; }
code="$(curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:16686/ || true)"
[[ "$code" =~ ^(200|301|302)$ ]] || { docker compose logs --tail=100 jaeger >&2; echo "Jaeger UI probe failed: HTTP $code" >&2; exit 94; }
echo "Jaeger UI HTTP status: $code"
docker compose logs --tail=60 jaeger
echo "JAEGER_STAGE=PASS"
echo "LIMITATION: all-in-one in-memory storage is temporary and is not WORM or durable audit storage."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only Jaeger')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'jaeger'
        }
        break
    }

    'OtelCollector' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
docker compose pull otel-collector
docker compose up -d --no-deps otel-collector
id="$(docker compose ps -q otel-collector)"
[[ -n "$id" ]] || { echo "OTel Collector container was not created" >&2; exit 101; }
for i in $(seq 1 30); do
  status="$(docker inspect -f '{{.State.Status}}' "$id")"
  [[ "$status" == "running" ]] && break
  [[ "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=100 otel-collector >&2; exit 102; }
  sleep 5
done
[[ "$status" == "running" ]] || { docker compose logs --tail=100 otel-collector >&2; echo "Collector startup timeout" >&2; exit 103; }
docker compose logs --tail=100 otel-collector
echo "OTEL_COLLECTOR_STAGE=PROCESS_RUNNING"
echo "LIMITATION: current Compose has no Collector health_check extension; end-to-end OTLP ingest/export and trace propagation require a real app or versioned test sender in P7."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only OpenTelemetry Collector')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'otel-collector'
        }
        break
    }

    'ZabbixServer' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
# Read only selected image reference (never print secrets).
image_ref="$(sed -n 's/^ZABBIX_SERVER_IMAGE=//p' .env | tail -n 1)"
if [[ ! "$image_ref" =~ ^[a-z0-9./_-]+@sha256:[0-9a-f]{64}$ ]]; then
  echo "BLOCKED: ZABBIX_SERVER_IMAGE must be pinned to verified repository@sha256:64-hex image" >&2
  exit 115
fi
docker compose --profile monitoring pull zabbix-server
docker compose --profile monitoring up -d --no-deps zabbix-server
id="$(docker compose --profile monitoring ps -q zabbix-server)"
[[ -n "$id" ]] || { echo "Zabbix Server container was not created" >&2; exit 111; }
for i in $(seq 1 60); do
  status="$(docker inspect -f '{{.State.Status}}' "$id")"
  [[ "$status" == "running" ]] && break
  [[ "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=120 zabbix-server >&2; exit 112; }
  sleep 5
done
[[ "$status" == "running" ]] || { docker compose logs --tail=120 zabbix-server >&2; echo "Zabbix Server startup timeout" >&2; exit 113; }
docker compose logs --tail=120 zabbix-server
echo "ZABBIX_SERVER_STAGE=PROCESS_RUNNING"
echo "LIMITATION: verify database readiness and server availability from Zabbix Web/Agent in the next substep; host Agent 2 is installed separately."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only Zabbix Server')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'zabbix-server'
        }
        break
    }

    'ZabbixWeb' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
docker compose config --quiet
# Read only selected image reference (never print secrets).
image_ref="$(sed -n 's/^ZABBIX_WEB_IMAGE=//p' .env | tail -n 1)"
if [[ ! "$image_ref" =~ ^[a-z0-9./_-]+@sha256:[0-9a-f]{64}$ ]]; then
  echo "BLOCKED: ZABBIX_WEB_IMAGE must be pinned to verified repository@sha256:64-hex image" >&2
  exit 115
fi
docker compose --profile monitoring pull zabbix-web
docker compose --profile monitoring up -d --no-deps zabbix-web
id="$(docker compose --profile monitoring ps -q zabbix-web)"
[[ -n "$id" ]] || { echo "Zabbix Web container was not created" >&2; exit 121; }
for i in $(seq 1 60); do
  code="$(curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:8081/ || true)"
  [[ "$code" =~ ^(200|301|302)$ ]] && break
  status="$(docker inspect -f '{{.State.Status}}' "$id")"
  [[ "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=120 zabbix-web >&2; exit 122; }
  sleep 5
done
[[ "$code" =~ ^(200|301|302)$ ]] || { docker compose logs --tail=120 zabbix-web >&2; echo "Zabbix Web HTTP probe failed: $code" >&2; exit 123; }
echo "Zabbix Web HTTP status: $code"
docker compose logs --tail=80 zabbix-web
echo "ZABBIX_WEB_STAGE=PASS"
echo "ACTION: login through SSH tunnel, change initial Admin password and verify host Agent 2/metrics."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only Zabbix Web')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'zabbix-web'
        }
        break
    }

    'Monitoring' {
        throw "Bulk monitoring startup is disabled. Run -Stage ZabbixServer, review its checklist/Gate, then run -Stage ZabbixWeb."
    }

    'Search' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
cat > /etc/sysctl.d/99-b2bplatform-opensearch.conf <<'EOF'
vm.max_map_count=262144
EOF
sysctl --system
docker compose config --quiet
docker compose --profile search pull opensearch
docker compose --profile search up -d --no-deps opensearch
id="$(docker compose --profile search ps -q opensearch)"
[[ -n "$id" ]] || { echo "OpenSearch container was not created" >&2; exit 131; }
for i in $(seq 1 90); do
  status="$(docker inspect -f '{{.State.Status}}' "$id")"
  [[ "$status" == "running" ]] && break
  [[ "$status" == "exited" || "$status" == "dead" ]] && { docker compose logs --tail=150 opensearch >&2; exit 132; }
  sleep 5
done
[[ "$status" == "running" ]] || { docker compose logs --tail=150 opensearch >&2; echo "OpenSearch startup timeout" >&2; exit 133; }
sysctl vm.max_map_count
docker compose logs --tail=120 opensearch
echo "OPENSEARCH_STAGE=PROCESS_RUNNING"
echo "LIMITATION: verify authenticated cluster health and resource pressure manually. OpenSearch is a search projection, not primary/WORM audit storage."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Start and verify only OpenSearch')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'opensearch'
        }
        break
    }


    'ApplicationNetwork' {
        if (-not $ConfirmPostgresRecoveryReady -or -not $ConfirmMaintenanceWindow) {
            throw 'ApplicationNetwork may recreate PostgreSQL. Require -ConfirmPostgresRecoveryReady and -ConfirmMaintenanceWindow after inspecting the corresponding recovery evidence and approved change window.'
        }
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
[[ -f compose.application.yaml ]] || { echo "compose.application.yaml is missing; prepare the application overlay first." >&2; exit 135; }
docker compose -f compose.yaml -f compose.application.yaml config --quiet

old_id="$(docker compose ps -q postgres)"
[[ -n "$old_id" ]] || { echo "PostgreSQL must already be running before attaching application DB networks." >&2; exit 136; }
old_status="$(docker inspect -f '{{.State.Health.Status}}' "$old_id")"
[[ "$old_status" == "healthy" ]] || { echo "PostgreSQL must be healthy before applying the application network overlay; current health=$old_status." >&2; exit 144; }
old_volume="$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql"}}{{.Name}}{{end}}{{end}}' "$old_id")"
[[ -n "$old_volume" ]] || { echo "Could not identify the persistent PostgreSQL volume; refusing network update." >&2; exit 137; }

echo "Existing PostgreSQL container: $old_id"
echo "Persistent PostgreSQL volume: $old_volume"
echo "Applying application overlay to PostgreSQL. The container may be recreated/restarted; the named data volume must remain unchanged."
docker compose -f compose.yaml -f compose.application.yaml up -d --no-deps postgres

new_id="$(docker compose -f compose.yaml -f compose.application.yaml ps -q postgres)"
[[ -n "$new_id" ]] || { echo "PostgreSQL container is missing after overlay update." >&2; exit 138; }
new_volume="$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql"}}{{.Name}}{{end}}{{end}}' "$new_id")"
[[ "$new_volume" == "$old_volume" ]] || { echo "PostgreSQL volume changed: before=$old_volume after=$new_volume" >&2; exit 139; }

status=""
for i in $(seq 1 60); do
  status="$(docker inspect -f '{{.State.Health.Status}}' "$new_id")"
  [[ "$status" == "healthy" ]] && break
  [[ "$status" == "unhealthy" || "$status" == "exited" || "$status" == "dead" ]] && { docker compose -f compose.yaml -f compose.application.yaml logs --tail=120 postgres >&2; exit 140; }
  sleep 5
done
[[ "$status" == "healthy" ]] || { docker compose -f compose.yaml -f compose.application.yaml logs --tail=120 postgres >&2; echo "PostgreSQL health timeout after application network update" >&2; exit 141; }

network_keys=""
while IFS= read -r network_id; do
  [[ -n "$network_id" ]] || continue
  key="$(docker network inspect -f '{{index .Labels "com.docker.compose.network"}}' "$network_id")"
  network_keys="$network_keys $key"
done < <(docker inspect -f '{{range $name, $net := .NetworkSettings.Networks}}{{$net.NetworkID}}{{"\n"}}{{end}}' "$new_id")

for required in data cp_data tenant_data; do
  printf '%s\n' "$network_keys" | tr ' ' '\n' | grep -Fxq "$required" || { echo "PostgreSQL is not attached to required Compose network '$required'. Actual keys:$network_keys" >&2; exit 142; }
done

ports="$(docker port "$new_id" 5432/tcp || true)"
[[ -z "$ports" ]] || { echo "PostgreSQL host port must not be published: $ports" >&2; exit 143; }

echo "PostgreSQL container after overlay: $new_id"
echo "Persistent volume unchanged: $new_volume"
echo "PostgreSQL Compose network keys:$network_keys"
docker compose -f compose.yaml -f compose.application.yaml logs --tail=80 postgres
echo "APPLICATION_NETWORK_STAGE=PASS"
echo "LIMITATION: this stage may restart PostgreSQL. Proceed only in the approved maintenance window after confirming current DB backup/recovery readiness."
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Apply application DB network overlay to PostgreSQL and verify volume, health and network membership')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'application-network'
        }
        break
    }

    'Application' {
        if (-not $ApplicationService) {
            throw "For -Stage Application specify -ApplicationService api-gateway|bff|control-plane-api|tenant-domain-api|audit-projection."
        }
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
[[ -f compose.application.yaml ]] || { echo "compose.application.yaml is missing; copy and configure the application overlay first." >&2; exit 141; }
docker compose -f compose.yaml -f compose.application.yaml --profile application config --quiet
docker compose -f compose.yaml -f compose.application.yaml --profile application pull __APP_SERVICE__
docker compose -f compose.yaml -f compose.application.yaml --profile application up -d --no-deps __APP_SERVICE__
id="$(docker compose -f compose.yaml -f compose.application.yaml --profile application ps -q __APP_SERVICE__)"
[[ -n "$id" ]] || { echo "Application container was not created" >&2; exit 142; }
status="$(docker inspect -f '{{.State.Status}}' "$id")"
[[ "$status" == "running" ]] || { docker compose -f compose.yaml -f compose.application.yaml logs --tail=150 __APP_SERVICE__ >&2; exit 143; }
docker inspect -f 'Image={{.Config.Image}} ImageId={{.Image}} Status={{.State.Status}}' "$id"
docker compose -f compose.yaml -f compose.application.yaml logs --tail=100 __APP_SERVICE__
echo "APPLICATION_CONTAINER_STAGE=PROCESS_RUNNING"
echo "LIMITATION: container running is not a health or architecture PASS. Execute the component health, identity, mTLS, authorization and tenant-isolation checklist before accepting this component Gate."
'@
        $remoteBody = $remoteBody.Replace('__APP_SERVICE__', (ConvertTo-BashLiteral $ApplicationService))
        if ($PSCmdlet.ShouldProcess("$Target / $ApplicationService", 'Pull and start one application component only')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name ("application-" + $ApplicationService)
        }
        break
    }

    'SpaVerify' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
[[ -f scripts/verify-spa-assets.sh ]] || { echo "SPA verifier missing" >&2; exit 201; }
bash scripts/verify-spa-assets.sh
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Verify reviewed SPA assets without modifying the VM')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'spa-assets'
        }
        break
    }

    'NodeMap' {
        $remoteBody = @'
set -Eeuo pipefail
cd /opt/b2bplatform/prototype
[[ -f scripts/capture-node-map.sh ]] || { echo "Node map collector is missing from the deployed package." >&2; exit 150; }
bash scripts/capture-node-map.sh
'@
        if ($PSCmdlet.ShouldProcess($Target, 'Capture current VM, Docker network and container addressing without reading secrets')) {
            $result = Invoke-RemoteBash -Body $remoteBody
            Save-Evidence -Content $result -Name 'node-map'
        }
        break
    }

    'Verify' {
        $remoteBody = @'
set -Eeuo pipefail
echo "=== HOST ==="
. /etc/os-release
printf '%s\n' "$PRETTY_NAME"
nproc
free -h
uptime
echo "=== STORAGE ==="
findmnt /srv/b2bplatform || true
df -hT / /srv/b2bplatform
echo "=== DOCKER ==="
docker info --format 'DockerRootDir={{.DockerRootDir}}'
docker compose version
echo "=== COMPOSE ==="
cd /opt/b2bplatform/prototype
docker compose ps
echo "=== NETWORKS ==="
docker network ls
echo "=== VOLUMES ==="
docker volume ls
echo "=== LISTENERS ==="
ss -tulpn
echo "=== FIREWALL ==="
ufw status verbose || true
echo "=== RESOURCE USAGE ==="
docker stats --no-stream || true
echo "=== ENV FILE PERMISSIONS (values are not displayed) ==="
stat -c '%a %U:%G %n' .env
echo "Verification output complete. Review against ENV-001...ENV-129; do not treat container state as application/PoC PASS."
'@
        $result = Invoke-RemoteBash -Body $remoteBody
        Save-Evidence -Content $result -Name 'verification'
        break
    }
}

Write-Host "Stage '$Stage' finished. Complete the matching checklist in docs/02-architecture/03-prototype-installation-plan.md before proceeding."
