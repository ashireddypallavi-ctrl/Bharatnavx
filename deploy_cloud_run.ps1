param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectId,

    [Parameter(Mandatory = $true)]
    [string]$InstanceConnectionName,

    [string]$Region = "asia-south1",
    [string]$Service = "bharatnavx",
    [string]$Repository = "bharatnavx-repo",
    [string]$DbUser = "root",
    [Parameter(Mandatory = $true)]
    [string]$DbPassword,
    [Parameter(Mandatory = $true)]
    [string]$SecretKey,
    [string]$SmtpHost = "smtp.gmail.com",
    [string]$SmtpPort = "587",
    [string]$SmtpUser = "",
    [string]$SmtpPassword = "",
    [string]$SmtpFromEmail = ""
)

$ErrorActionPreference = "Stop"

$image = "$Region-docker.pkg.dev/$ProjectId/$Repository/bharatnavx:latest"

Write-Host "Setting project: $ProjectId"
gcloud config set project $ProjectId

Write-Host "Enabling APIs"
gcloud services enable run.googleapis.com sqladmin.googleapis.com artifactregistry.googleapis.com cloudbuild.googleapis.com

Write-Host "Creating Artifact Registry repository if missing"
$repoCheck = gcloud artifacts repositories list --location $Region --format="value(name)" | Select-String -Pattern "/$Repository$"
if (-not $repoCheck) {
    gcloud artifacts repositories create $Repository --repository-format=docker --location=$Region --description="BharatNavX images"
}

Write-Host "Building and pushing image via Cloud Build: $image"
gcloud builds submit --tag $image

$envVars = @(
    "DB_UNIX_SOCKET=/cloudsql/$InstanceConnectionName",
    "DB_USER=$DbUser",
    "DB_PASSWORD=$DbPassword",
    "DB_TOURISM=hyderabad_tourism",
    "DB_AUTH=bharatnavx_auth",
    "SECRET_KEY=$SecretKey",
    "SESSION_COOKIE_SECURE=1",
    "FLASK_DEBUG=0",
    "SMTP_HOST=$SmtpHost",
    "SMTP_PORT=$SmtpPort",
    "SMTP_USER=$SmtpUser",
    "SMTP_PASSWORD=$SmtpPassword",
    "SMTP_FROM_EMAIL=$SmtpFromEmail",
    "ALLOW_CONSOLE_OTP=0",
    "ALLOW_CONSOLE_EMAIL=0"
) -join ","

Write-Host "Deploying Cloud Run service: $Service"
gcloud run deploy $Service `
    --image $image `
    --region $Region `
    --platform managed `
    --allow-unauthenticated `
    --add-cloudsql-instances $InstanceConnectionName `
    --set-env-vars $envVars

Write-Host "Deployment complete."
gcloud run services describe $Service --region $Region --format="value(status.url)"
