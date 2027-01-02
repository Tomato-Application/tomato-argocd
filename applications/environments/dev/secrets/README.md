# Dev application External Secrets

These ExternalSecret resources materialize runtime credentials in the `tomato-app`
namespace using the namespace-scoped `tomato-app-aws-secrets-manager` SecretStore.
They do not contain credential values.

Create the following JSON-valued AWS Secrets Manager entries in us-east-1 before
expecting the ExternalSecrets to become Ready:

| Secret name | JSON properties |
|---|---|
| `tomato/dev/app/shared` | `JWT_SEC`, `INTERNAL_SERVICE_KEY` |
| `tomato/dev/app/database` | `MONGO_URI` |
| `tomato/dev/app/rabbitmq` | `RABBITMQ_URL` |
| `tomato/dev/app/authservice` | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` |
| `tomato/dev/app/paymentservice` | `CLOUD_SECRET_KEY`, `STRIPE_SECRET_KEY`, `RAZORPAY_KEY_SECRET` |

The app-scoped IAM role is limited to `tomato/dev/app/*`. Keep all values in
Secrets Manager; do not commit values or generated Kubernetes Secrets.

The database name remains `Zomato_Clone`, matching the current Auth,
Restaurant and Rider connection code. Configure Admin's non-secret `DB_NAME`
runtime setting to `Zomato_Clone` when its workload manifest is added.
Public identifiers and non-secret settings (for example Cloudinary name/API key,
Razorpay key ID and frontend Vite values) are not stored here.

This change only creates secret synchronization resources. It does not deploy
application workloads or modify their environment injection.
