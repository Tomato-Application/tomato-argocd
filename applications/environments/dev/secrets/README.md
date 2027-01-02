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
| `tomato/dev/app/paymentservice` | `CLOUD_NAME`, `CLOUD_API_KEY`, `CLOUD_SECRET_KEY`, `STRIPE_SECRET_KEY` |

The app-scoped IAM role is limited to `tomato/dev/app/*`. Keep all values in
Secrets Manager; do not commit values or generated Kubernetes Secrets.

The database name remains `Zomato_Clone`, matching the current Auth,
Restaurant and Rider connection code. Configure Admin's non-secret `DB_NAME`
runtime setting to `Zomato_Clone` when its workload manifest is added.

The Payment service uses Stripe for payments and Cloudinary for media uploads.
Razorpay is not part of the application configuration.

This change only defines secret synchronization resources and documentation;
application workloads are managed separately by their environment manifests.
