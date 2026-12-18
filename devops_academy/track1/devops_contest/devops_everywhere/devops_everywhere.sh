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

