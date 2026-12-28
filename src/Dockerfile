FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /repo
COPY global.json Hanois.slnx ./
COPY src/Directory.Build.props src/
ARG PROJECT
COPY src/$PROJECT/ src/$PROJECT/
RUN dotnet restore src/$PROJECT --locked-mode && dotnet publish src/$PROJECT --no-restore -o /out
FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /out .
ARG PROJECT
ENV APP_PROJECT=$PROJECT
USER $APP_UID
ENTRYPOINT ["sh","-c","exec dotnet Hanois.$APP_PROJECT.dll"]
