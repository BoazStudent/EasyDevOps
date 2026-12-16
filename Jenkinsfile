// Jenkinsfile voor EasyDevOps (TBM week 6) - draait op de CI-server ITM-BUILD-01 (Windows)
// CI: bij elke push wordt de frontend opgehaald, gebouwd, met Snyk getest en als artefact klaargezet.
// Continuous Delivery: elke geslaagde build gaat automatisch naar de testomgeving op itm-app-01;
//   naar productie pas na goedkeuring door de wijzigingsbeheerder (input-stap).
// Continuous Deployment: een standaardwijziging ([standaard] in het commitbericht) gaat zonder
//   goedkeuring door naar productie. Productie gebruikt Blue/Green op itm-app-01.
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
        // uitrollen naar itm-app-01 met de deploy-sleutel van svc-jenkins (ssh/scp van Git for Windows)
        SSH     = 'C:\\Program Files\\Git\\usr\\bin\\ssh.exe'
        SCP     = 'C:\\Program Files\\Git\\usr\\bin\\scp.exe'
        SSHOPTS = '-i C:/ProgramData/Jenkins/tools/ssh/id_ed25519_itm -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=C:/ProgramData/Jenkins/tools/ssh/known_hosts'
        DOEL    = 'itmadmin@192.168.139.150'
    }
    stages {
        stage('Info') {
            steps {
                echo "Build ${env.BUILD_NUMBER} van branch main"
                // provenance: wie heeft welke wijziging gedaan
                bat 'git log -1 --pretty=format:"%%h %%an: %%s"'
                script {
                    def bericht = bat(returnStdout: true, script: '@git log -1 --pretty=%%s').trim()
                    env.STANDAARD = bericht.contains('[standaard]') ? 'ja' : 'nee'
                    echo "Standaardwijziging (Continuous Deployment): ${env.STANDAARD}"
                }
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
                bat 'if exist publish rmdir /s /q publish'
                bat 'dotnet publish %PROJECT% -c Release --no-build -o publish'
                bat 'tar -czf easydevops.tgz -C publish .'
                archiveArtifacts artifacts: 'easydevops.tgz', fingerprint: true
            }
        }
        stage('Deploy test') {
            steps {
                // Continuous Delivery: elke geslaagde build automatisch naar de testomgeving
                bat '"%SCP%" %SSHOPTS% easydevops.tgz scripts/deploy.sh %DOEL%:/tmp/'
                bat '''"%SSH%" %SSHOPTS% %DOEL% "sed -i 's/\\r$//' /tmp/deploy.sh && bash /tmp/deploy.sh test %BUILD_NUMBER%"'''
            }
        }
        stage('Goedkeuring') {
            when { expression { env.STANDAARD != 'ja' } }
            steps {
                // handmatige stap van Continuous Delivery: de wijzigingsbeheerder beslist over productie
                timeout(time: 30, unit: 'MINUTES') {
                    input message: "Build ${env.BUILD_NUMBER} staat op test. Naar productie (Blue/Green) uitrollen?", ok: 'Uitrollen naar productie'
                }
            }
        }
        stage('Deploy productie (Blue/Green)') {
            steps {
                bat '"%SSH%" %SSHOPTS% %DOEL% "bash /tmp/deploy.sh productie %BUILD_NUMBER%"'
            }
        }
    }
    post {
        success { echo 'Pipeline geslaagd' }
        failure { echo 'Pipeline mislukt' }
        aborted { echo 'Niet naar productie: geen goedkeuring' }
    }
}
