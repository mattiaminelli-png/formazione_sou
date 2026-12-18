PORTSCANNER: Supponiamo di avere 2 VM sul vostro laptop che riescano a "vedersi" lato rete. Scrivere uno script Bash che si comporti come un "port scanner" per capire quali porte TCP sono in ascolto sull'altra VM. 
E' richiesto di farlo tramite un ciclo che invochi il comando nc (NetCat) e non usando l'apposita feature di tale comando. 
E' inoltre gradita la customizzazione dell'ip/host target e del range di porte da linea di comando tramite argomenti e relativa sanificazione dell'input.

```
#!/bin/bash
indirizzoip="^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])\.){3}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])$"

if [[ $# -ne 3 ]]; then
        echo "gli argomenti devono essere tre: un indirizzo IP e due porte"
        exit 1
fi
if [[ ! "$1" =~ $indirizzoip ]]; then
        echo "indirizzo ip non valido"
        exit 1
fi

if [[ ! $2 =~ ^[1-9][0-9]{0,4}$ || ! $3 =~ ^[1-9][0-9]{0,4}$ || $3 -gt 65535 || $2 -gt $3 ]]; then
        echo "le porte non sono valide devono andare da 1 a 65535 e la porta iniziale deve essere minore o uguale a quella finale"
        exit 1
fi

for (( i="$2"; i<="$3"; i++)); do 
        if nc -w 1 "$1" "$i" < /dev/null > /dev/null 2>&1; then
                echo "la porta $i è aperta" 
        else
            	continue #echo "la porta $i è chiusa"
        fi
done
```
A seconda di quello che voglio ottenere si può modificare l'else nella riga 27, perchè mantenendo il continue osservo solo quali sono 
le porte aperte; mentre senza il continue osserverò per ogni porta chiusa il messaggio.
