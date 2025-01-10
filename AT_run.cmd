@echo off

set timeout=900000
set tags="TestCategory=Automated"
if not defined env set env="uat"

if not defined browser set browser=default
if not defined testRunType set testRunType=Gui
if not defined slackNotificationsEnabled set slackNotificationsEnabled=false
if not defined runtimeNotificationsEnabled set runtimeNotificationsEnabled=false
if not defined localDBType set localDBType=OriginalDb

if not defined externalOptions set externalOptions=--use-fake-ui-for-media-stream;--use-fake-device-for-media-stream;--headless

dotnet test ATFramework\ATFramework.sln --filter:%tags% ^
-- TestRunParameters.Parameter(name=\"browser\", value=\"%browser%\") ^
TestRunParameters.Parameter(name=\"env\", value=\"%env%\") ^
TestRunParameters.Parameter(name=\"externalOptions\", value=\"%externalOptions%\") ^
TestRunParameters.Parameter(name=\"testRunType\", value=\"%testRunType%\") ^
TestRunParameters.Parameter(name=\"localDBType\", value=\"%localDBType%\")