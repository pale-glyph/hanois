# hanois
Health Integration

## Google Health workout viewer

Install the .NET 10 SDK. In [Google Cloud](https://console.cloud.google.com/), enable Google Health API, configure the Google Auth Platform consent screen and add your Google account as a test user in testing mode. Add the read-only scope `https://www.googleapis.com/auth/googlehealth.activity_and_fitness.readonly`. Create a Web application OAuth client with this exact authorized redirect URI:

    http://localhost:5080/oauth/callback

Run in the project directory with your client values:

    dotnet user-secrets set Google:ClientId "YOUR_CLIENT_ID"
    dotnet user-secrets set Google:ClientSecret "YOUR_CLIENT_SECRET"
    dotnet run --environment Development --urls http://localhost:5080

Open http://localhost:5080 and choose Continue with Google. Use the same hostname throughout. For deployment use HTTPS and configure Google__ClientId and Google__ClientSecret on the server.

GET /login starts OAuth with PKCE. GET /api/exercises returns up to 20 exercise data points from Google Health v4. Pass nextPageToken as the URL-encoded pageToken query parameter for another page. A 401 requires signing in again. Tokens live in server memory for the session, with a 55-minute sign-in limit. Restarting clears tokens. POST /logout ends the local session.

[Google Health list method](https://developers.google.com/health/reference/rest/v4/users.dataTypes.dataPoints/list)

## Kubernetes

Register this additional Google Web application redirect URI exactly:

    https://poc.hanois.lab-2.paleglyph.com/oauth/callback

The upstream proxy terminates HTTPS and forwards HTTP to the default Kubernetes ingress class. Preserve the Host header poc.hanois.lab-2.paleglyph.com and handle HTTPS redirects at the proxy. IngressHost pins the public HTTPS origin for OAuth.

On first deployment, paste the Google OAuth client ID and client secret when prompted. The secret input is hidden. Subsequent runs reuse the Kubernetes Secret hanois-google. Run `./run.sh --update-google` to replace both values and redeploy. Run from a host with Docker and kubectl access:

    ./run.sh

The default image is 127.0.0.1:5000/hanois with a fresh tag per run. The script uses curl to check the registry and starts a loopback-only registry:2 container named hanois-registry with persistent volume hanois-registry-data if unavailable. This assumes Docker and the Kubernetes node can both reach the same local registry at 127.0.0.1:5000. For multiple nodes use a shared address, e.g. `HANOIS_IMAGE=registry.lan:5000/hanois:v1 HANOIS_NAMESPACE=hanois ./run.sh`. Configure the node runtime for HTTP if the registry uses plain HTTP. The script uses the current kubectl context and defaults to its namespace when HANOIS_NAMESPACE is omitted. It sets up Google credentials, builds and pushes the image, applies kubernetes.yaml and waits up to five minutes for rollout. Open https://poc.hanois.lab-2.paleglyph.com/ after rollout. The API is available at /api/exercises on that host.

Use one replica because session tokens are in memory. Recreate causes brief downtime and requires signing in again after deployment.

## Body measurements

Add `https://www.googleapis.com/auth/googlehealth.health_metrics_and_measurements.readonly` to Google Auth Platform → Data Access alongside activity and fitness. Sign out and reconnect after deploying. GET /api/weight, /api/body-fat and /api/height use the same session and pageToken as exercises. The UI displays kilograms, percentages and centimeters.
