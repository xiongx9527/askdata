@echo off
setlocal
REM askdata-server Docker 部署: build / up / down / restart / status / log
REM 用法: scripts\docker.bat {build|up|down|restart|status|log}
REM 可覆盖变量: IMAGE (镜像名), M2REPO (宿主 Maven 本地仓库)
set "APP_HOME=%~dp0.."
set "COMPOSE_FILE=%APP_HOME%\deploy\docker\docker-compose.yml"
set "DOCKERFILE=%APP_HOME%\deploy\docker\Dockerfile"
if "%IMAGE%"=="" set "IMAGE=askdata-server:latest"
if "%M2REPO%"=="" set "M2REPO=%USERPROFILE%\.m2\repository"

set "CMD=%~1"
if "%CMD%"=="build" goto build
if "%CMD%"=="up" goto up
if "%CMD%"=="down" goto down
if "%CMD%"=="restart" goto restart
if "%CMD%"=="status" goto status
if "%CMD%"=="log" goto log
echo 用法: %0 {build^|up^|down^|restart^|status^|log}
exit /b 1

:build
if not exist "%APP_HOME%\askdata-server\web\dist" (
  echo 前端产物缺失：请先执行 cd askdata-server\web 然后 npm install 和 npm run build 1>&2
  exit /b 1
)
echo 构建镜像 %IMAGE% ，M2REPO=%M2REPO%
pushd "%APP_HOME%"
set "DOCKER_BUILDKIT=1"
docker buildx build -f "%DOCKERFILE%" --build-context "m2repo=%M2REPO%" -t "%IMAGE%" .
set "RC=%ERRORLEVEL%"
popd
exit /b %RC%

:up
docker compose -f "%COMPOSE_FILE%" up -d
exit /b %ERRORLEVEL%

:down
docker compose -f "%COMPOSE_FILE%" down
exit /b %ERRORLEVEL%

:restart
docker compose -f "%COMPOSE_FILE%" down
docker compose -f "%COMPOSE_FILE%" up -d
exit /b %ERRORLEVEL%

:status
docker compose -f "%COMPOSE_FILE%" ps
exit /b %ERRORLEVEL%

:log
docker compose -f "%COMPOSE_FILE%" logs -f askdata
exit /b %ERRORLEVEL%
