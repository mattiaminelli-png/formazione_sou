**IPV4 REGEX**: Scrivere una o piu' espressioni regolari (in OR) che 
matchino tutti i possibili indirizzi ipv4 in decimal dottet notation.


inizialmente avevo risolto nel seguente modo:
```
(([1-9]?[0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\.){3}([1-9]?[0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])
```
confrontandomi con i miei colleghi però ho notato che scrivendo in 
quest'ordine con un IP del genere 100.30.200.100 si sarebbe fermato a 
100.30.200.10 percui anche se avessi messo parole attaccate ai numeri li 
avrebbe presi ugualmente.
percui ho risolto:
```
\<(([1-9]?[0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\.){3}([1-9]?[0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\>
```

oppure invertendo l'ordine
```
((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])\.){3}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])
```

