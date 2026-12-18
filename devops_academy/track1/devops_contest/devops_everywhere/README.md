ID: devops_everywhere
Difficoltà: semplice

Creare un progetto Vagrant. Tramite un provisioner a vostra scelta (shell scripting, Puppet, Ansible, Chef, ecc...) configurate una macchina Linux ( nessuna preferenza sulla distribuzione ). Sarete liberi di decidere cosa far fare alla macchina. L'importante è che sia portabile. Colui che analizzerà il vostro progetto dovrà eseguire 'vagrant up' e utilizzarla.

Se non conoscete Vagrant, questo è il momento giusto!!!.
Il progetto deve veramente essere di base. Date spazio alla fantasia, potete configurare anche una web radio per quanto mi riguarda. L’aspetto fantasioso sarà un dato preferenziale.
## Struttura del progetto

```
devops_everywhere/
├── Vagrantfile            # configurazione della VM
├── devops_everywhere.sh   # script di provisioning
└── README.md              # questo file
```

## Il Vagrantfile

```
# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # Box Rocky Linux 9, versione fissata per la portabilità
  config.vm.box = "bento/rockylinux-9"
  config.vm.box_version = "202510.26.0" 

  config.vm.network "forwarded_port", guest: 80, host: 8080, host_ip: "127.0.0.1"
  
  # risorse della VM
  config.vm.provider "virtualbox" do |vb|
    vb.memory = "1024"
    vb.cpus = 1
  end

  config.vm.post_up_message = "Controlla la pagina http://localhost:8080 per un dolce augurio"  

  #Provisioning: installazione e configurazione di Apache
  config.vm.provision "shell", path: "devops_everywhere.sh"

end
```
Ho creato la VM con la box bento/rockylinux-9 (Rocky Linux 9), fissandone la versione per la portabilità. Ho assegnato 1 GB di RAM e 1 CPU, e ho configurato un port forwarding che rende Apache raggiungibile su `http://localhost:8080` , solo dal computer host. 

## Il provisioning 

```
#!/bin/bash

dnf install -y httpd
systemctl enable --now httpd

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="it">
<head>
  <meta charset="UTF-8">
  <title>Buone Feste!</title>
</head>
<body style="background-color: darkred; color: white; text-align: center;">
  <h1>Buone Feste!</h1>
  <p>Tanti auguri di Buon Natale e Felice Anno Nuovo</p>
</body>
</html>
EOF

cat > /etc/motd <<EOF
==============================================
   Benvenuto nella mia VM!
   C'è un piccolo regalo per te 
   che hai scaricato questo progetto
----------------------------------------------
   http://localhost:8080
==============================================
EOF
firewall-cmd --permanent --add-service=http
firewall-cmd --reload
```

Il provisioning installa Apache, lo avvia e lo abilita all'avvio della VM, crea una pagina web di auguri e un messaggio di benvenuto, e apre la porta 80 nel firewall, che resta attivo.