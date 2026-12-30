[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[^\s@]+@[^\s@]+\.[^\s@]+$')]
    [string]$AdminEmail,

    [string]$AwsProfile = "tomato-dev",
    [string]$AwsRegion = "us-east-1",
    [string]$SecretName = "tomato/dev/langfuse",
    [string]$KmsKeyId = "alias/tomato-dev-secrets",
    [switch]$Overwrite
)

$ErrorActionPreference = "Stop"

function New-RandomHex([int]$ByteCount) {
    $bytes = [byte[]]::new($ByteCount)
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return [BitConverter]::ToString($bytes).Replace("-", "").ToLowerInvariant()
}

function New-RandomBase64Url([int]$ByteCount) {
    $bytes = [byte[]]::new($ByteCount)
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    throw "AWS CLI is required."
}

& aws sts get-caller-identity --region $AwsRegion --profile $AwsProfile *> $null
if ($LASTEXITCODE -ne 0) {
    throw "AWS profile '$AwsProfile' is not authenticated or cannot call STS."
}

& aws secretsmanager describe-secret --secret-id $SecretName --region $AwsRegion --profile $AwsProfile *> $null
$exists = ($LASTEXITCODE -eq 0)
if ($exists -and -not $Overwrite) {
    throw "Secret '$SecretName' already exists. Refusing to rotate it. Use -Overwrite only for an intentional, coordinated credential rotation."
}

$adminPasswordSecure = Read-Host "Set the initial Langfuse owner password" -AsSecureString
if ($adminPasswordSecure.Length -lt 16) {
    throw "Use an initial owner password with at least 16 characters."
}

$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($adminPasswordSecure)
try {
    $adminPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)

    $s3User = New-RandomHex 12
    $s3Password = New-RandomHex 24
    $seaweedConfig = @{
        identities = @(
            @{
                name = $s3User
                credentials = @(
                    @{
                        accessKey = $s3User
                        secretKey = $s3Password
                    }
                )
                actions = @("Admin", "Read", "Write", "List", "Tagging")
            }
        )
    } | ConvertTo-Json -Depth 10 -Compress

    $secret = [ordered]@{
        salt = New-RandomBase64Url 32
        "encryption-key" = New-RandomHex 32
        "nextauth-secret" = New-RandomBase64Url 32
        "postgresql-password" = New-RandomBase64Url 32
        "postgres-superuser" = "postgres"
        "postgres-database" = "langfuse"
        "postgres-username" = "langfuse"
        "clickhouse-password" = New-RandomBase64Url 32
        "redis-password" = New-RandomBase64Url 32
        "s3-user" = $s3User
        "s3-password" = $s3Password
        "seaweedfs_s3_config" = $seaweedConfig
        "init-user-email" = $AdminEmail
        "init-user-password" = $adminPassword
        "init-org-id" = "tomato-dev"
        "init-project-id" = "tomato-agent-platform"
        "init-project-name" = "Tomato Agent Platform"
        "init-project-public-key" = "pk-lf-$(New-RandomHex 24)"
        "init-project-secret-key" = "sk-lf-$(New-RandomHex 32)"
    }

    $secretJson = $secret | ConvertTo-Json -Depth 10 -Compress
    if ($exists) {
        & aws secretsmanager put-secret-value --secret-id $SecretName --secret-string $secretJson --region $AwsRegion --profile $AwsProfile *> $null
    } else {
        & aws secretsmanager create-secret --name $SecretName --kms-key-id $KmsKeyId --secret-string $secretJson --region $AwsRegion --profile $AwsProfile *> $null
    }

    if ($LASTEXITCODE -ne 0) {
        throw "AWS Secrets Manager write failed. Check the selected profile, KMS key and IAM permissions."
    }

    Write-Host "Langfuse bootstrap secret is stored at $SecretName in $AwsRegion."
    Write-Host "The initial owner email is $AdminEmail. The password you entered was not printed."
    Write-Host "Do not run this script again after Langfuse initializes unless you intentionally want to rotate credentials and understand the application impact."
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    $adminPasswordSecure.Dispose()
    $adminPassword = $null
    $secretJson = $null
    $secret = $null
    $seaweedConfig = $null
    $s3Password = $null
}
