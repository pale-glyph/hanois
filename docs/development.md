# Developer setup

Use the .NET 10 SDK (global.json permits later 10.0 feature bands), Node 24 with npm 11, Docker and Helm 4. Run from the repository root. Hanois.slnx builds src/Api, src/GoogleHealth, src/Projection and their shared test project src/SmokeTests. Run the SolidJS frontend from src/web. The PoC lives separately in src/poc. Project files pin direct packages and packages.lock.json files lock transitives. The web package lock selects Solid 1, Vite 7, TypeScript 5 and Tailwind 4. The parse5 override picks up the patched parser used by the Solid compiler.

```sh
dotnet tool restore
dotnet restore Hanois.slnx --locked-mode
dotnet csharpier check src/{Api,GoogleHealth,Projection,SmokeTests}
dotnet build Hanois.slnx --no-restore
dotnet test Hanois.slnx --no-build
cd src/web
npm ci
npm run check
npm run typecheck
npm test
npm run build
```

Format from the root with `dotnet csharpier format src/{Api,GoogleHealth,Projection,SmokeTests}` and `npm --prefix src/web run format`. CSharpier is provisional pending identification of the requested csharpify package.

Start each process in its own terminal from the root. Open the URL printed by Vite and check the connection. Ctrl+C stops each host.

```sh
dotnet run --project src/Api --urls http://localhost:8080
npm --prefix src/web run dev
dotnet run --project src/GoogleHealth
dotnet run --project src/Projection
```

The API returns `{"status":"ok"}` on GET /api/health. Workers idle until shutdown. No external dependencies or accounts are needed. Run `sh build-images.sh` from the root for all four Linux images. Set PREFIX and TAG to select a registry path and version. Publishing is manual. See [deployment](deployment.md).
