@echo off
echo ================================
echo Publishing MySuperToDo Blazor WASM
echo ================================

set REMOTEUSER=silverfox1948
set REMOTEHOST=ionos
set REMOTETARGET=/home/silverfox1948/myapps/mysupertodo

dotnet publish ".\MySuperToDo\MySuperToDo.csproj" -c Release -o ".\publish"
if %ERRORLEVEL% neq 0 (
    echo Publish failed.
    goto failed
)

echo ================================
echo Publish complete.
echo ================================
echo Stopping Caddy on %REMOTEHOST%
echo ================================

ssh %REMOTEHOST% "sudo systemctl stop caddy"
if %ERRORLEVEL% neq 0 (
    echo Failed to stop Caddy.
    goto failed
)

echo ================================
echo Clearing folder on %REMOTEHOST%
echo ================================

ssh %REMOTEHOST% "sudo rm -rf %REMOTETARGET%/*"
if %ERRORLEVEL% neq 0 (
    echo Failed to clear REMOTEHOST folder.
    goto failed
)

echo ================================
echo REMOTEHOST folder cleared.
echo ================================
echo Copying new build to %REMOTEHOST% via tar-over-ssh
echo ================================

:: IMPORTANT: tar-over-ssh requires Git Bash tar + ssh
:: Use Windows path conversion for Git Bash tar
"C:\Program Files\Git\bin\bash.exe" -c "tar -cf - -C publish/wwwroot . | ssh %REMOTEUSER%@%REMOTEHOST% 'tar -xf - -C %REMOTETARGET%'"
if %ERRORLEVEL% neq 0 (
    echo Copy failed.
    goto failed
)

echo ================================
echo Replacing appsettings.json on %REMOTEHOST%
echo ================================

scp ".\publish\wwwroot\appsettings.json.ignore" %REMOTEUSER%@%REMOTEHOST%:%REMOTETARGET%/appsettings.json
if %ERRORLEVEL% neq 0 (
    echo Failed to replace appsettings.json.
    goto failed
)

echo ================================
echo appsettings.json replaced.
echo ================================
echo Copy complete.
echo ================================

echo ================================
echo Restarting Caddy on %REMOTEHOST%
echo ================================

ssh %REMOTEHOST% "sudo systemctl restart caddy"
if %ERRORLEVEL% neq 0 (
    echo Failed to restart Caddy.
    goto failed
)

echo ================================
echo Caddy restarted successfully.
echo ================================
echo Deployment complete.
echo ================================

echo.
echo Press any key to exit...
pause >nul
exit /b 0


:failed
echo.
echo Deployment failed.
echo Press any key to exit...
pause >nul
exit /b 1
