## Förutsättningar

    Docker & Docker Compose installerat. https://docs.docker.com/engine/install/ubuntu/

    Nvidia Container Toolkit installerat på din värddator (krävs för att Docker ska kunna prata med ditt grafikkort).
    https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html

Struktur på din mapp

Innan du startar, se till att du har följande struktur:
Plaintext

├── .env
├── Dockerfile
├── docker-compose.yml
└── project_code/      <-- Här lägger du din kod/dina repos

## Hur du använder systemet
1. Starta miljön

Fyll i din .env-fil först. Starta sedan containern med:
Bash

docker compose up --build -d

Detta bygger imagen och startar Jupyter Lab i bakgrunden.
2. Komma åt Jupyter Notebook

Öppna din webbläsare och gå till http://localhost:8888.
(För att se token/lösenord för att logga in, kör docker logs safe_dev_env).
3. Använda Claude Code / Gå in i containern

För att köra Claude Code eller använda terminalen (med Git och Conda aktiverat), "hoppar du in" i containern via din vanliga terminal:
Bash

docker exec -it safe_dev_env bash

Väl där inne kan du köra:
Bash

claude

Eftersom din ANTHROPIC_API_KEY skickas med via .env är du redan inloggad.
3. Säkerhetsaspekter (Svar på dina specifika önskemål)
Stänga av/på nätverk

I din .env-fil styr du detta:

    Internet PÅ: CONTAINER_NETWORK_MODE=bridge (Krävs när du ska köra git push/pull eller installera nya paket via pip/conda).

    Internet AV: CONTAINER_NETWORK_MODE=none (Perfekt när du kör lokal inference eller vill att Claude Code absolut inte ska kunna skicka data utåt).

    Obs: Du måste köra docker compose down och docker compose up -d för att ändringen ska träda i kraft.

# Hantering av lokalt Git-repo och SSH

    Säker nyckelhantering: Din SSH-nyckel (id_rsa) mappas in som skrivskyddad (:ro). Även om en skadlig kodsekvens skulle köras i containern kan den inte radera eller modifiera din privata nyckel på värddatorn.

    Skydd mot "Remote Deletion": Det bästa sättet att skydda ditt remote-repo från att raderas (t.ex. git push origin --delete main eller force push) är att sätta upp Branch Protection Rules på din lokala Git-server (t.ex. i GitLab/Gitea/GitHub). Du bör stänga av "Allow force push" och kräva pull requests för main/master. Docker i sig kan inte hindra Git-kommandon från att skickas, så det skyddet måste ligga på servern.

# GPU-support
Genom deploy.resources.reservations i docker-compose.yml skickas ditt Nvidia-kort rakt in i containern. Inne i containern (och i Jupyter) kommer torch.cuda.is_available() att returnera True, redo för tyngre modeller.


Steg 3: Öppna miljön i VS Code

    Starta dina containrar som vanligt i terminalen:
    Bash

    docker compose up -d

    Öppna projektmappen i VS Code (File -> Open Folder...).

    Längst ner i vänstra hörnet på VS Code ser du nu en grön/blå liten knapp (eller en pop-up i nedre högra hörnet som säger "Folder contains a Dev Container configuration...").

    Klicka på den lilla knappen i hörnet och välj "Reopen in Container".

VS Code kommer nu att starta en lokal server inuti din Docker-container. Första gången tar det ett litet ögonblick eftersom VS Code installerar Python- och Jupyter-tilläggen inuti containern.
Hur du kör källkod och anteckningsböcker nu

    Terminalen: Om du öppnar en ny terminal i VS Code (Ctrl+Shift+   ) kommer du nu *inte* vara på din lokala dator. Du är direkt inuti containern som root, redo att skriva claude` eller köra Python-skript.

    Jupyter Notebooks (.ipynb): Du behöver inte längre gå via webbläsaren (på port 8888). Du kan öppna en .ipynb-fil direkt i VS Code. Högst upp till höger i notebook-fönstret klickar du på "Select Kernel" -> "Python Environments..." och väljer din Conda-miljö (dev_env). Nu kan du köra dina celler interaktivt med full GPU-support direkt i VS Code-fönstret!

När du är klar klickar du bara på den gröna/blå knappen i hörnet igen och väljer "Reopen Folder Locally" för att gå ur containern.

Genom deploy.resources.reservations i docker-compose.yml skickas ditt Nvidia-kort rakt in i containern. Inne i containern (och i Jupyter) kommer torch.cuda.is_available() att returnera True, redo för tyngre modeller.
