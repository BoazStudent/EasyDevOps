#!/usr/bin/env bash
# deploy.sh - rolt EasyDevOps uit op itm-app-01 (wordt aangeroepen door de Jenkins-pipeline)
#   deploy.sh test <build>       Continuous Delivery: elke build automatisch naar de testomgeving
#   deploy.sh productie <build>  Blue/Green: geteste build naar de niet-actieve kleur, daarna omschakelen
set -euo pipefail
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
MODUS="$1"; BUILD="$2"; BASIS="$HOME/easydevops"
mkdir -p "$BASIS"

rooktest() {   # smoke test: start de app en controleer de uitvoer
  local uit
  uit=$(dotnet "$1/EasyDevOps.dll") || return 1
  echo "$uit" | grep -q "EasyDevOps" || return 1
  echo "$uit" | grep "Versie" || true
}

case "$MODUS" in
  test)
    rm -rf "$BASIS/test" && mkdir -p "$BASIS/test"
    tar -xzf /tmp/easydevops.tgz -C "$BASIS/test"
    echo "$BUILD" > "$BASIS/test/BUILD"
    rooktest "$BASIS/test" || { echo "Rooktest op test mislukt (build $BUILD)"; exit 1; }
    echo "Testomgeving: build $BUILD staat op itm-app-01 en werkt"
    ;;
  productie)
    [ "$(cat "$BASIS/test/BUILD" 2>/dev/null)" = "$BUILD" ] || { echo "Build $BUILD staat niet op test, eerst testen"; exit 1; }
    OUD=$(basename "$(readlink "$BASIS/live" 2>/dev/null || echo geen)")
    if [ "$OUD" = "blue" ]; then NIEUW=green; else NIEUW=blue; fi
    rm -rf "$BASIS/$NIEUW" && cp -r "$BASIS/test" "$BASIS/$NIEUW"
    if rooktest "$BASIS/$NIEUW"; then
      ln -sfn "$BASIS/$NIEUW" "$BASIS/live"
      echo "Blue/Green: live wijst nu naar $NIEUW (build $BUILD), was $OUD"
    else
      echo "Rooktest op $NIEUW mislukt: live blijft op $OUD (rollback)"; exit 1
    fi
    ;;
  *) echo "gebruik: deploy.sh test|productie <build>"; exit 2 ;;
esac
echo "live = $(basename "$(readlink "$BASIS/live" 2>/dev/null || echo geen)") (build $(cat "$BASIS/live/BUILD" 2>/dev/null || echo -))"
