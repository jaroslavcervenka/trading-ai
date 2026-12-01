# Zřízení a zabezpečení VPS

Server má přístup k účtu s penězi, proto je zabezpečení součástí projektu, ne doplněk. Postup počítá s Ubuntu LTS. Příkazy jsou vodítko, přesnou podobu ověřte proti aktuální verzi systému.

## Parametry

- 2 jádra, 4 GB paměti, 40 GB disku. Poloha serveru nerozhoduje.
- Pevná veřejná adresa (hodí se pro omezení přístupu u brokera).
- Systémový čas v UTC.

## 1. Uživatel a přihlášení

```bash
adduser deploy
usermod -aG sudo deploy
# z vlastního počítače nahrát veřejný klíč:
ssh-copy-id deploy@SERVER
```

V `/etc/ssh/sshd_config`:

```
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
```

Před odhlášením ověřte v druhém okně, že přihlášení klíčem funguje. Pak `sudo systemctl restart ssh`.

## 2. Firewall a ochrana

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw enable
sudo apt install fail2ban unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

Docker umí pravidla firewallu obejít. Proto se porty kontejnerů zveřejňují vždy jen na místní adrese (`127.0.0.1:5432:5432`), nikdy bez ní.

## 3. Čas

```bash
sudo timedatectl set-timezone UTC
timedatectl status   # synchronizace musí být aktivní
```

## 4. Docker

Nainstalujte Docker Engine a doplněk Compose podle oficiálního návodu pro danou verzi systému. Uživatele `deploy` přidejte do skupiny `docker`.

## 5. Rozložení na serveru

```
/opt/tradingai/repo      repozitář
/opt/tradingai/env       soubory .env (práva 600, vlastník deploy)
/opt/tradingai/data      svazky databáze
/opt/tradingai/backups   místní kopie záloh před odesláním
```

Papírové a ostré prostředí mají vlastní soubor `.env`, vlastní projekt Compose a vlastní databázi. Ostré se zakládá až ve fázi 3.

## 6. Přístup k repozitáři

Server stahuje kód klíčem jen pro čtení (deploy key). Do repozitáře ze serveru nic nezapisuje.

## 7. Brána brokera

- Běží v kontejneru, port API jen na místní adrese.
- V nastavení brány povolit připojení pouze z místní adresy.
- U brokera, pokud to účet umožňuje: samostatný uživatel pro API a omezení přístupu na adresu serveru.
- Brána vyžaduje pravidelné přihlášení s dvoufázovým ověřením. Systém musí odhlášení poznat a upozornit na ně.

## 8. Zálohy

- Denní výpis databáze, zašifrovaný, odeslaný mimo server (jiný poskytovatel než VPS).
- Klíč k zálohám mít uložený i mimo server, jinak je záloha po ztrátě serveru k ničemu.
- Obnovu vyzkoušet hned, ne až bude potřeba.

## 9. Hlídání

- **Zevnitř:** úlohy hlásí chyby na telefon.
- **Zvenčí:** služba, která čeká na pravidelné hlášení a ozve se, když nepřijde. Musí běžet jinde než na tomto serveru.
- **Zdroje:** upozornění při zaplnění disku nad 80 %.

## 10. Kontrola před uzavřením

- [ ] Přihlášení heslem a přihlášení uživatele root nefunguje
- [ ] Zvenčí je otevřený jen port SSH (ověřit skenem z jiného stroje)
- [ ] Po restartu serveru vše samo naběhne
- [ ] Soubory `.env` mají práva 600 a nejsou v repozitáři
- [ ] Automatické aktualizace jsou zapnuté
- [ ] Záloha odešla mimo server a obnova byla vyzkoušena
- [ ] Vnější hlídání ohlásilo schválně zastavený plánovač
