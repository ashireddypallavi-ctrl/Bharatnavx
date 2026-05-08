# Deploy BharatNavX to Google Cloud Run

This project is ready for Google Cloud Run using a container image and Cloud SQL (MySQL).

## 1) Prerequisites

- Google Cloud project with billing enabled
- `gcloud` CLI installed and authenticated
- Docker installed locally (only if using local build)
- Cloud SQL for MySQL instance created
- Databases created:
  - `hyderabad_tourism`
  - `bharatnavx_auth`

## 2) Set variables (PowerShell)

```powershell
$PROJECT_ID = "your-gcp-project-id"
$REGION = "asia-south1"
$SERVICE = "bharatnavx"
$REPO = "bharatnavx-repo"
$IMAGE = "$REGION-docker.pkg.dev/$PROJECT_ID/$REPO/bharatnavx:latest"
$INSTANCE_CONNECTION_NAME = "your-project:asia-south1:your-mysql-instance"
```

## 3) Enable required services

```powershell
gcloud config set project $PROJECT_ID
gcloud services enable run.googleapis.com sqladmin.googleapis.com artifactregistry.googleapis.com cloudbuild.googleapis.com
```

## 4) Create Artifact Registry repository (one-time)

```powershell
gcloud artifacts repositories create $REPO --repository-format=docker --location=$REGION --description="BharatNavX images"
```

If it already exists, this command can be skipped.

## 5) Build and push the container

Using Cloud Build (recommended):

```powershell
gcloud builds submit --tag $IMAGE
```

## 6) Deploy to Cloud Run with Cloud SQL connection

```powershell
gcloud run deploy $SERVICE `
  --image $IMAGE `
  --region $REGION `
  --platform managed `
  --allow-unauthenticated `
  --add-cloudsql-instances $INSTANCE_CONNECTION_NAME `
  --set-env-vars "DB_UNIX_SOCKET=/cloudsql/$INSTANCE_CONNECTION_NAME,DB_USER=your_db_user,DB_PASSWORD=your_db_password,DB_TOURISM=hyderabad_tourism,DB_AUTH=bharatnavx_auth,SECRET_KEY=your_long_random_secret,SESSION_COOKIE_SECURE=1,FLASK_DEBUG=0" `
  --set-env-vars "SMTP_HOST=smtp.gmail.com,SMTP_PORT=587,SMTP_USER=your_email,SMTP_PASSWORD=your_app_password,SMTP_FROM_EMAIL=your_email,ALLOW_CONSOLE_OTP=0,ALLOW_CONSOLE_EMAIL=0"
```

## 7) Initialize schema/data in Cloud SQL

Run your SQL/scripts against the Cloud SQL instance (from Cloud Shell or a trusted environment):

- `schema.sql`
- `PRODUCTION_DATABASE_EXPORT_PART1.sql`
- `PRODUCTION_DATABASE_EXPORT_PART2.sql`
- Optional sync scripts if needed

## 8) Post-deploy checks

- Open the Cloud Run service URL
- Verify login/signup flow
- Verify tour planner pages load data
- Verify admin dashboard queries both databases
- Check logs:

```powershell
gcloud run services logs read $SERVICE --region $REGION --limit 100
```

## Notes

- The app now supports either:
  - `DB_UNIX_SOCKET` (Cloud SQL on Cloud Run), or
  - `DB_HOST` + `DB_PORT` (local/dev or external DB)
- For production, always use a strong `SECRET_KEY`.
