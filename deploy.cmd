@echo off
setlocal DisableDelayedExpansion
where git >nul 2>nul || (
    echo Git for Windows bulunamadi.
    exit /b 1
)
set "entry=%~dp0scripts\deploy.sh"
set "entry=%entry:\=/%"
git -c "alias.dfs-publish=!bash" dfs-publish "%entry%"
exit /b %errorlevel%
