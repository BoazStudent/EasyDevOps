// Jenkinsfile voor EasyDevOps (TBM week 6) - draait op de CI-server ITM-BUILD-01 (Windows)
// CI: bij elke push via de GitHub-webhook wordt de frontend opgehaald, gebouwd,
// met Snyk op kwetsbaarheden getest en als artefact klaargezet.
pipeline {
    agent any
    triggers {
        githubPush()   // start de pipeline bij elke push via de GitHub-webhook
    }
    environment {
        DOTNET_ROOT                 = 'C:\\ProgramData\\Jenkins\\tools\\dotnet8'
        DOTNET_CLI_HOME             = 'C:\\ProgramData\\Jenkins\\tools\\dotnethome'
        NUGET_PACKAGES              = 'C:\\ProgramData\\Jenkins\\tools\\nuget'
        DOTNET_CLI_TELEMETRY_OPTOUT = '1'
        DOTNET_NOLOGO               = '1'
        PATH                        = "C:\\ProgramData\\Jenkins\\tools\\dotnet8;${env.PATH}"
        PROJECT                     = 'frontend\\EasyDevOps\\EasyDevOps.csproj'
    }
    stages {
        stage('Info') {
            steps {
                echo "Build ${env.BUILD_NUMBER} van branch main"
                // provenance: wie heeft welke wijziging gedaan
                bat 'git log -1 --pretty=format:"%%h %%an: %%s"'
            }
        }
        stage('Tools') {
            steps {
                // .NET 8 SDK eenmalig installeren op de buildserver (daarna wordt hij hergebruikt)
                powershell '''
                    if (-not (Test-Path "$env:DOTNET_ROOT\\dotnet.exe")) {
                        Write-Host ".NET 8 SDK wordt geinstalleerd in $env:DOTNET_ROOT"
                        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                        Invoke-WebRequest -UseBasicParsing https://dot.net/v1/dotnet-install.ps1 -OutFile "$env:TEMP\\dotnet-install.ps1"
                        & "$env:TEMP\\dotnet-install.ps1" -Channel 8.0 -InstallDir $env:DOTNET_ROOT -NoPath
                    } else {
                        Write-Host ".NET 8 SDK is al aanwezig"
                    }
                '''
                bat 'dotnet --version'
            }
        }
        stage('Restore') {
            steps {
                bat 'dotnet restore %PROJECT%'
            }
        }
        stage('Build') {
            steps {
                bat 'dotnet build %PROJECT% -c Release --no-restore'
            }
        }
        stage('Securitytest') {
            steps {
                // Snyk controleert de NuGet-afhankelijkheden op bekende kwetsbaarheden
                snykSecurity(
                    snykInstallation: 'snyk',
                    snykTokenId: 'e72e3396-b3dd-497c-82b9-79914f8f9f36',   // Snyk API Token-credential in Jenkins
                    targetFile: 'frontend/EasyDevOps/obj/project.assets.json',
                    severity: 'high',
                    failOnIssues: true
                )
            }
        }
        stage('Publish') {
            steps {
                bat 'dotnet publish %PROJECT% -c Release --no-build -o publish'
                archiveArtifacts artifacts: 'publish/**', fingerprint: true
            }
        }
    }
    post {
        success { echo 'Pipeline geslaagd' }
        failure { echo 'Pipeline mislukt' }
    }
}
