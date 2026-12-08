# Øving 6 – kjøreoppskrift (PowerShell)

Én mappe, én kodebase, to miljøer. De skilles av `key` i en delt AzureRM-backend.

```
module06/
├── backend/                                    ← Del A: bootstrap-stacken (lokal state, ALDRI destroy)
│   ├── main.tf  variables.tf  outputs.tf  .gitignore
│   ├── terraform.tfvars.example                 ← kopieres til terraform.tfvars (ignorert av Git)
├── backend.hcl                                 ← genereres i A4, skrives aldri for hånd
├── main.tf                                     ← backend "azurerm" {} – tom, fylles ved init
├── variables.tf  locals.tf  outputs.tf
├── dev.tfvars  prod.tfvars                     ← HVA som bygges
├── local_backend_override.tf.example           ← bare for å lage en lokal state å migrere (B6)
└── modules/network/       
.github/workflows/verifiser-azure.yml           ← Del D (i roten av repoet)
```

## To PowerShell-regler før du starter

1. **Sett hele argumentet i anførselstegn når det inneholder punktum.** PowerShell deler
   `-var-file=dev.tfvars` i to ved punktumet, og Terraform svarer med *Too many command line
   arguments*. Skriv derfor `"-var-file=dev.tfvars"` og `"-backend-config=backend.hcl"`.
2. **`ARM_SUBSCRIPTION_ID` gjelder bare i vinduet der den ble satt.** Sett den på nytt i hvert
   nytt PowerShell-vindu:
   ```powershell
   $env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
   ```

Sjekk også at `terraform version` viser 1.16 eller nyere.

---

## Del A – bootstrap-stacken

### A1. Finn service principal-ens object-ID

```powershell
az login --tenant "6980af2f-acfc-4513-ac50-552bcfdb01a0"
az ad sp list --display-name "<dinAppName>" --query "[].id" --output tsv
az ad sp show --id "<Application (client) ID fra Overview>" --query id -o tsv
```

De to siste kommandoene skal gi **samme** GUID. Object ID-en på appens Overview-side er
App Registration-objektet, ikke service principal-en, og er derfor feil verdi.

### A2. Fyll inn verdiene

```powershell
cd module06\backend
Copy-Item terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars   # lim inn object-ID-en fra A1, sjekk kortnavn
```

### A3. Rull ut backenden

```powershell
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
terraform init        # lokal state – det er meningen
terraform fmt
terraform validate
terraform apply       # 10 to add: RG, storage, container, Key Vault, 6 rolletildelinger
```

Kontroller `keep`-taggen. Subscriptionen er delt, så filtrer på ditt kortnavn:

```powershell
az resource list --tag keep=true --query "[?tags.student=='sb95'].{navn:name, type:type}" -o table
az group list    --tag keep=true --query "[?tags.student=='sb95'].name" -o table
```

`az resource list` tar ikke med ressursgrupper, så sjekk ressursgruppa med den andre
kommandoen. Til sammen skal du se tre: `rg-demo-backend-sb95`, `stdemosb95` og `kv-demo-sb95`.

Kontroller at alle seks rolletildelingene står i staten:

```powershell
terraform state list | Select-String role_assignment
```

### A4. Skriv backend.hcl ut av outputen

```powershell
terraform output -raw backend_hcl | Out-File -Encoding ascii ..\backend.hcl
Get-Content ..\backend.hcl
```

Bruk ikke `>`. I Windows PowerShell 5.1 lagrer den fila som UTF-16, og den kan ikke Terraform
lese. Fila skal ha fire linjer og **ingen `key`**.

> **Ta vare på `backend\terraform.tfstate`.** Den er det eneste som husker backenden. Den kan
> også inneholde storage-kontoens tilgangsnøkler i klartekst, siden alt Terraform kjenner
> verdien til havner i state (kardinalregelen fra modul 3). Derfor commites den aldri.

Rolletildelinger kan bruke noen minutter før de virker. Får du 403 i Del B, vent litt og prøv
igjen.

---

## Del B – flytt nettverket opp

### B5. Backend-blokken

Den er allerede klar i `main.tf`: `backend "azurerm" {}`, `azurerm ~> 5.4` og
`required_version >= 1.16.0`.

### B6. Lag en lokal state, og migrer den opp

Har du allerede en lokal `terraform.tfstate` i `module06`, hopper du over steg 1–3.
Ellers lager du en først, slik at det finnes noe å migrere:

```powershell
cd ..                                                       # tilbake til module06
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv

# 1. Kjør midlertidig på lokal state (override-fila erstatter backend-blokken)
Copy-Item local_backend_override.tf.example local_backend_override.tf
terraform init
terraform apply "-var-file=dev.tfvars"                      # 3 to add
Test-Path terraform.tfstate                                 # True – staten ligger på disken

# 2. Fjern overstyringen, så gjelder backend "azurerm" {} igjen
Remove-Item local_backend_override.tf

# 3. Migrer – svar yes på «Do you want to copy existing state to the new backend?»
terraform init "-backend-config=backend.hcl" "-backend-config=key=dev/network.tfstate" -migrate-state
```

Se etter `Successfully configured the backend "azurerm"`. Bevis at staten ble med:

```powershell
terraform fmt
terraform validate
terraform apply "-var-file=dev.tfvars"   # skal si «No changes» – ikke 3 to add
terraform output
Remove-Item terraform.tfstate*           # i module06 – ALDRI i backend\ – den lokale kopien trengs ikke lenger
```

Står det `3 to add` her, ble `-migrate-state` glemt eller du svarte `no`. Avbryt, og kjør
init på nytt.

### B7. Bytt til prod, uten å røre dev

```powershell
terraform init "-backend-config=backend.hcl" "-backend-config=key=prod/network.tfstate" -reconfigure
terraform apply "-var-file=prod.tfvars"  # 3 to add – IKKE «must be replaced»
```

### B8. To adskilte states

```powershell
az storage blob list --container-name tfstate --account-name stdemosb95 --auth-mode login --output table
az group list --query "[?starts_with(name, 'sb95-iac-')].name" -o table
```

Du skal se blobene `dev/network.tfstate` og `prod/network.tfstate`, og ressursgruppene
`sb95-iac-dev-rg` og `sb95-iac-prod-rg`.

---

## Del C – to ting du ikke så i modul 5

### C9. Hva -reconfigure beskytter deg mot

Du står nå på prod. Bytt til dev **uten** `-reconfigure`:

```powershell
terraform init "-backend-config=backend.hcl" "-backend-config=key=dev/network.tfstate"
```

Terraform husker prod-konfigurasjonen i `.terraform\`. Du får enten feilen
`Backend configuration changed`, eller et tilbud om å kopiere staten, altså å overskrive dev
med prod. Svar **no**. Kjør så riktig kommando, så du står på dev før C10:

```powershell
terraform init "-backend-config=backend.hcl" "-backend-config=key=dev/network.tfstate" -reconfigure
```

### C10. Låsen

Bruk `destroy` i vindu 1, ikke `apply`. Dev har ingen endringer, så `apply` avslutter med
«No changes» uten å spørre, og låsen slippes før du rekker å teste. `destroy` stopper alltid
ved et ja/nei-spørsmål mens låsen holdes.

**Vindu 1** (`module06`):
```powershell
terraform destroy "-var-file=dev.tfvars"
# STOPP ved «Enter a value:» – ikke svar ennå
```

**Vindu 2** (nytt PowerShell-vindu, samme mappe):
```powershell
cd <sti>\module06
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
terraform plan "-var-file=dev.tfvars"
# → Error acquiring the state lock  (med ID, Who og Created)
```

Svar `no` i vindu 1, og kjør `plan` i vindu 2 igjen. Nå går det.

`terraform force-unlock <ID>` brukes bare når en kjøring har krasjet og du *vet* at ingen
annen kjøring pågår.

---

## Del D – nøkkelfri identitet

> **Repoet må ligge i fagets organisasjon.** `segnibirru/demo-repo-workspace-folder` ligger på
> en personlig konto. Bruk Del D-repoet ditt i fagets organisasjon, og kopier
> `.github/workflows/verifiser-azure.yml` dit.

### D11. Organization ID og Repository ID

```powershell
gh api orgs/<org-navn> --jq .id
gh api repos/<org-navn>/<repo-navn> --jq .id
```

Uten `gh`: vis kildekoden til repo-siden (Ctrl+U) og søk etter `dimension-user_id` og
`dimension-repository_id`. Sjekk at `dimension-user_login` er organisasjonsnavnet.

### D12. Tre federated credentials

Portalen: **App registrations → Owned applications → din app → Certificates & secrets →
Federated credentials → + Add credential**

| Felt | Verdi |
|---|---|
| Scenario | GitHub Actions deploying Azure resources |
| Issuer | standardverdien |
| Organization / Organization ID | fra D11 |
| Repository / Repository ID | fra D11 |
| **Entity type** | **Environment** (ikke Branch) |
| Based on selection | `dev` (deretter `test`, `prod`) |
| Name | `github-dev` (deretter `github-test`, `github-prod`) |

Før du trykker **Add**: Subject identifier skal slutte på `:environment:dev`.
Kontroller alle tre etterpå:

```powershell
az ad app federated-credential list --id "<client-id>" --query "[].{navn:name, subject:subject}" -o table
```

### D13. Verifiser at tilliten virker

I Del D-repoet, under **Settings**:

1. **Environments → New environment:** lag `dev`, `test` og `prod`, med små bokstaver og
   nøyaktig samme navn som i subject-strengen.
2. **Secrets and variables → Actions → Variables** (ikke Secrets):

| Variabel | Hent verdien med |
|---|---|
| `AZURE_CLIENT_ID` | Application (client) ID fra appens Overview |
| `AZURE_TENANT_ID` | `az account show --query tenantId -o tsv` |
| `AZURE_SUBSCRIPTION_ID` | `az account show --query id -o tsv` |

Alternativt med `gh`:

```powershell
$repo = "<org-navn>/<repo-navn>"
"dev","test","prod" | ForEach-Object { gh api -X PUT "repos/$repo/environments/$_" | Out-Null }
gh variable set AZURE_CLIENT_ID       --repo $repo --body "<client-id>"
gh variable set AZURE_TENANT_ID       --repo $repo --body (az account show --query tenantId -o tsv)
gh variable set AZURE_SUBSCRIPTION_ID --repo $repo --body (az account show --query id -o tsv)
```

3. Legg `.github/workflows/verifiser-azure.yml` i **roten** av repoet, og push til `main`.
4. **Actions → Verifiser innlogging mot Azure → Run workflow**. Kjør én gang med hvert miljø
   (`dev`, `test`, `prod`). Tre grønne kjøringer betyr at alle tre credentials virker.

**Feilsøking:** Får du `AADSTS70021` / `AADSTS700213: No matching federated identity record
found`, viser feilmeldingen subject-strengen GitHub sendte. Sammenlign den tegn for tegn med
Subject identifier i portalen. Har portalen `@<org-id>` og `@<repo-id>` i strengen mens
GitHub sendte bare navnene, velger du **Edit (optional)** på Subject identifier og fjerner
dem: `repo:<org-navn>/<repo-navn>:environment:dev`.

---

## Del E – rydd opp nettverket, la backenden stå

```powershell
terraform init "-backend-config=backend.hcl" "-backend-config=key=dev/network.tfstate" -reconfigure
terraform destroy "-var-file=dev.tfvars"

terraform init "-backend-config=backend.hcl" "-backend-config=key=prod/network.tfstate" -reconfigure
terraform destroy "-var-file=prod.tfvars"
```

**Ingen `terraform destroy` i `backend\`.** De to blobene blir liggende i containeren, men er
tomme. Det er riktig: et regnskap over null ressurser er fortsatt et regnskap.

---

## Sjekkliste

| Punkt | Hvor |
|---|---|
| SP-object-ID verifisert med `az ad sp show` | A1 |
| `backend/` med main/variables/outputs + `terraform.tfvars` i `.gitignore` | `backend/.gitignore` |
| `backend/main.tf` uten backend-blokk | `backend/main.tf` |
| Versjonering + 7 dagers soft delete | `blob_properties` i `backend/main.tf` |
| Seks rolletildelinger | `terraform state list \| Select-String role_assignment` |
| Tre ressurser med `keep=true` | A3 |
| `backend.hcl` generert fra output, uten `key` | A4 |
| `backend "azurerm" {}` uten hardkodede verdier | `main.tf` |
| dev mot `key=dev/network.tfstate` | B6 |
| prod mot `key=prod/network.tfstate` med `-reconfigure` | B7 |
| To blober | B8 |
| `Error acquiring the state lock` sett | C10 |
| Tre credentials med `:environment:` | D12 |
| `destroy` for begge miljøer | Del E |
| `backend/` står fortsatt | – |

## Hva som skal i Git

Commit: alt i `module06/` (inkludert begge `.terraform.lock.hcl`), `dev.tfvars`, `prod.tfvars`
og workflow-fila. Ikke commit: `backend/terraform.tfvars`, `*.tfstate`, `.terraform/` og
`local_backend_override.tf`. Disse holdes ute av `.gitignore`.
