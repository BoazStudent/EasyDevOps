# EasyDevOps

EasyDevOps is een maatwerk-app voor de Internationale Transport Maatschappij (ITM).
De app moet ITM helpen om Development (Dev) en Operations (Ops) beter te laten samenwerken,
zodat wijzigingen aan de informatiesystemen sneller, vaker en met minder storingen in gebruik komen.

Dit is de eerste versie (v0.1). Op dit moment bestaat de app alleen uit een eenvoudige frontend.

## Mappenstructuur

| Map | Inhoud |
| --- | --- |
| `frontend/` | Het applicatiecomponent Frontend: wat de gebruiker te zien krijgt (.NET 8) |
| `backend/` | Het applicatiecomponent Backend: logica en gegevens (volgt later) |
| `scripts/` | Scripts voor installatie en beheer van EasyDevOps |

## Snel starten

Op een Ubuntu-server installeert en start het installatiescript alles in één keer:

```bash
curl -fsSL https://raw.githubusercontent.com/BoazStudent/EasyDevOps/main/scripts/install.sh -o install.sh
bash install.sh
```

Lokaal (met .NET SDK 8 geïnstalleerd):

```bash
dotnet run --project frontend/EasyDevOps
```

## Over dit project

Gemaakt door Boaz Delorge (593120) voor de module Technisch Beheer & Monitoring, HBO-ICT, Hogeschool Saxion.
