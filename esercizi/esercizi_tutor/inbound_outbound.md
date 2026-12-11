# ESERCIZI NSG

Promemoria teorico NSG

- Inbound (in entrata): si valuta l'IP SOURCE.
- Outbound (in uscita): si valuta l'IP DESTINATION.
- In inbound la destinazione è la mia subnet; in outbound la sorgente è la mia subnet.
- Le regole si leggono per priority CRESCENTE (numero più basso = letta prima).
- Alla PRIMA regola che corrisponde ci si ferma (Allow o Deny); le successive non contano.
- Una regola corrisponde solo se TUTTI i campi corrispondono (source, destination, porta, protocollo). Basta un campo diverso e si passa alla regola successiva.
- Allow = il pacchetto passa. Deny = il pacchetto viene bloccato.
- Priority delle regole personalizzate: da 100 a 4096. Quelle di default: da 65000 a 65500.

## Tag di servizio

| Tag               | Contenuto                                                                       |
| ----------------- | ------------------------------------------------------------------------------- |
| VirtualNetwork    | Address space della VNet + VNet in peering + reti on-prem collegate             |
| Internet          | IP pubblici che non rientrano negli altri tag                                   |
| AzureLoadBalancer | 168.63.129.16 (IP virtuale della piattaforma Azure, usato per gli health probe) |

## Regole di default

### Inbound
| Prio  | Nome                          | Source            | Azione |
|-------|-------------------------------|-------------------|--------|
| 65000 | AllowVnetInBound              | VirtualNetwork    | Allow  |
| 65001 | AllowAzureLoadBalancerInBound | AzureLoadBalancer | Allow  |
| 65500 | DenyAllInBound                | Any               | Deny   |

### Outbound
| Prio  | Nome                  | Destination    | Azione |
|-------|-----------------------|----------------|--------|
| 65000 | AllowVnetOutBound     | VirtualNetwork | Allow  |
| 65001 | AllowInternetOutBound | Internet       | Allow  |
| 65500 | DenyAllOutBound       | Any            | Deny   |

In sintesi: da fuori non entra nessuno (tranne rete e Load Balancer), dall'interno si può uscire.

## IP privati (RFC1918)

| CIDR           | Range                         |
|----------------|-------------------------------|
| 10.0.0.0/8     | 10.0.0.0 – 10.255.255.255     |
| 172.16.0.0/12  | 172.16.0.0 – 172.31.255.255   |
| 192.168.0.0/16 | 192.168.0.0 – 192.168.255.255 |
## NSG A – VNet 10.0.0.0/16, subnet 10.0.1.0/24

Inbound

| Prio        | Nome                | Source         | Dest | Port | Proto | Azione |
|-------------|---------------------|----------------|------|------|-------|--------|
| 100         | Allow-HTTPS-Partner | 203.0.113.0/25 | Any  | 443  | TCP   | Allow  |
| 200         | Deny-Partner-Block  | 203.0.113.0/24 | Any  | Any  | Any   | Deny   |
| 65000–65500 | Default             |                |      |      |       |        |

Outbound

| Prio        | Nome      | Source | Dest     | Port | Proto | Azione |
|-------------|-----------|--------|----------|------|-------|--------|
| 100         | Deny-SMTP | Any    | Internet | 25   | TCP   | Deny   |
| 65000–65500 | Default   |        |          |      |       |        |

**Esercizio 1.** Inbound da 203.0.113.77, TCP 443.
essendo inbound valuto l'IP Source 203.0.113.77
passa la regola con Priorità 100, perchè sono rispettati la porta(433), il protocollo (TCP) e l'IP rientra nella rete con subnetmask /25 perchè ho 2^1=2 subnet da 2^7=128 indirizzi, quindi del quarto ottetto la rete è .0 e broadcast è .127. L'indirizzo IP del nostro esercizio rientra nel range di IP scritto nella regola (203.0.113.0 a 203.0.113.127)
**La regola 100 corrisponde**, quindi le regole successive (200 e default) non vengono valutate.
La connessione HTTPS è consentita.


**Esercizio 2.** Inbound da 203.0.113.130, TCP 443.
traffico in entrata, valuto quindi l'IP source 203.0.113.130 che non rientra nella regola a priorità 100, ma rientra nella regola a priorità 200 poichè con subnetmask /24 il range va da 203.0.113.0 a 203.0.113.255, mentre per /25 da 0 a 127 o sarebbe potuto essere da 128 a 255 ma l'IP source indicava rete .0 e non .128.
per questa **regola(200) in protocollo e porta c'è scritto ANY percui le considero valide
Il pacchetto non passa, azione Prio 200=Deny**
non vengono considerate le regole di default. quindi ho considerato prima la regola 100 e non rispecchia l'IP source  poi sono passato a le altre


**Esercizio 3.** Outbound verso 10.0.2.20, TCP 25.
traffico in uscita valuto l'IP destination; la regola a priorità 100 ha come destinazione internet, percui è una regola che impedisce collegamento SMTP percui l'invio delle email. in questa regola la porta e il protocollo corrispondono ma non corrisponde la destinazione; dato che la mia subnet è 10.0.1.0/24 e l'Outbound è verso 10.0.2.20, la destinazione non è verso internet ma verso qualcuno nella VNet 10.0.0.0/16 che va da 10.0.0.0 a 10.0.255.255, percui la **regola di default dell'outbound è AllowVnetOutBound 65000 quindi permette l'invio di email**. 


## NSG B – VNet 10.1.0.0/16, subnet 10.1.2.0/24

Inbound

| Prio        | Nome             | Source        | Dest | Port   | Proto | Azione |
|-------------|------------------|---------------|------|--------|-------|--------|
| 100         | Allow-SSH-Office | 192.0.2.64/26 | Any  | 22     | TCP   | Allow  |
| 110         | Allow-Web        | Internet      | Any  | 80,443 | TCP   | Allow  |
| 200         | Deny-SSH-Any     | Any           | Any  | 22     | TCP   | Deny   |
| 65000–65500 | Default          |               |      |        |       |        |

Outbound

| Prio        | Nome              | Source | Dest     | Port | Proto | Azione |
|-------------|-------------------|--------|----------|------|-------|--------|
| 100         | Deny-Internet-Out | Any    | Internet | Any  | Any   | Deny   |
| 65000–65500 | Default           |        |          |      |       |        |

**Esercizio 4.** Outbound verso 172.32.5.5, TCP 443.
traffico in uscita valuto l'IP destination, la regola a priorità 100 blocca qualsiasi protocollo e porta verso internet, percui dato che l'outbound è verso 172.32.5.5 che è un indirizzo IP pubblico,(il range privato va da 172.16.0.0 – 172.31.255.255 essendo 172.16.0.0/12) corrisponde la destinazione, la porta e il protocollo che sono (Any) della regola percui verrà **eseguita la regola a Prio 100 e quindi bloccata l'azione**  


**Esercizio 5.** Inbound da 192.0.2.100, TCP 22.
traffico in entrata, valuto l'IP source. 
la regola NSGB 100 ha un indirizzo IP di sorgente 192.0.2.64/26 (da 192.0.2.64 a 192.0.2.127), porta 22 e TCP come protocollo. in questo esercizio il traffico in entrata viene da un indirizzo IP all'interno del range della regola 192.0.2.64/26 con porta 22 e TCP percui **risponde ai requisiti della regola a priorità 100** percui viene permesso il collegamento tramite ssh. le altre regole non vengono calcolate perchè si ferma alla prima regola. 


**Esercizio 6.** Inbound da 192.0.2.127, TCP 22.
traffico in entrata valuto l'IP source.
il range degli IP della priorità 100 è 192.0.2.64/26 (da 192.0.2.64 a 192.0.2.127), e l'indirizzo IP del nostro esercizio è 192.0.2.127 che sarebbe l'indirizzo di broadcast,  però nel calcolo appunto Network e broadcast non sono esclusi nelle regole NGS, percui matcha anche questo. oltre all'IP sorgente anche la porta 22 e il protocollo TCP **corrispondono alle regole (100)** percui l'esito passa e le altre regole non vengono considerate.


## NSG C – VNet 10.2.0.0/16, subnet 10.2.5.0/24

Inbound

| Prio        | Nome         | Source       | Dest | Port | Proto | Azione |
|-------------|--------------|--------------|------|------|-------|--------|
| 100         | Allow-DB-App | 10.2.5.16/28 | Any  | 5432 | TCP   | Allow  |
| 200         | Deny-DB-Rest | 10.2.0.0/16  | Any  | 5432 | TCP   | Deny   |
| 65000–65500 | Default      |              |      |      |       |        |

**Esercizio 7.** Inbound da 10.2.5.32, TCP 5432.
valuto l'IP source traffico in entrata. il range degli IP della priorità 100 è 10.2.5.16/28(da 10.2.5.16 a 10.2.5.31). In questo esercizio l'indirizzo IP 10.2.5.32 cerca di collegarsi al database PostgreSQL (porta 5432). la prima regola a priorità 100 il range IP sorgente non viene rispettato percui si passa alla regola successiva che ha range 10.2.0.0 a 10.2.255.255, inoltre la porta è 5432 e il protocollo TCP, percui alla fine, **rispecchia i campi di questa regola (200) e nega l'accesso(Deny). 


**Esercizio 8.** Inbound da 10.2.5.31, TCP 5432.
valuto l'IP source (10.2.5.31) traffico in entrata. il range degli IP della priorità 100 è 10.2.5.16/28(da 10.2.5.16 a 10.2.5.31). Network e broadcast non sono esclusi nelle regole NGS, percui matcha anche questo, il nostro IP source corrisponde al range, inoltre anche porta e protocollo corrispondono ai campi della regola a **priorità 100. percui permesso il collegamento azione(Allow)**. Le altre regole non vengono prese in considerazione


**Esercizio 9.** Inbound da 10.2.5.15, TCP 5432.
l'indirizzo IP sorgente 10.2.5.15 non rientra nel range degli IP della regola a priorità 100, ma il suo range sta nella subnet che va da .0 a .15. passando alla regola successiva la 200 a un range che va da 10.2.0.0 a 10.2.255.255 percui rientra in questo range, inoltre corrispondono anche i campi porta e protocollo percui viene **eseguita l'azione Deny della regola a priorità 200.**


## NSG D – VNet 10.3.0.0/16, subnet 10.3.8.0/24

Inbound

| Prio        | Nome         | Source       | Dest | Port | Proto | Azione |
|-------------|--------------|--------------|------|------|-------|--------|
| 100         | Allow-Mgmt   | 10.3.16.0/20 | Any  | 22   | TCP   | Allow  |
| 200         | Deny-All-SSH | Any          | Any  | 22   | TCP   | Deny   |
| 65000–65500 | Default      |              |      |      |       |        |

**Esercizio 10.** Inbound da 10.3.31.200, TCP 22.
indirizzo IP sorgente è 10.3.31.200. la regola a priorità 100 ha un range che va da 10.3.16.0 a 10.3.31.255, inoltre ha campi con porta 22 e protocollo TCP. quindi corrisponde a tutti e campi e **svolge l'azione Allow della regola a priorità 100.** 


**Esercizio 11.** Inbound da 10.3.32.5, TCP 22.
l'indirizzo IP sorgente non corrisponde al range dell'indirizzo IP della regola a priorità 100(da 10.3.16.0 a 10.3.31.255), fa parte della subnet successiva, quindi si passa alla regola successiva dove vengono rispecchiati tutti i campi di sorgente, porta e protocollo percui **eseguita l'azione Deny(200)**


**Esercizio 12.** Inbound da 10.3.15.250, TCP 22.
l'indirizzo IP sorgente in questo caso non corrisponde al range dell'indirizzo IP della regola a priorità 100 (da 10.3.16.0 a 10.3.31.255), ma fa parte della subnet precedente. 
percui si passa alla regola successiva dove vengono rispecchiati tutti i campi sorgente,porta e protocollo percui **eseguita l'azione Deny (200)**

**Esercizio 13.** Inbound da 10.3.24.9, TCP 22.
l'indirizzo IP sorgente 10.3.24.9 rientra nel range della regola a priorità 100 (da 10.3.16.0 a 10.3.31.255) e inoltre anche porta e protocollo corrispondono, percui viene **eseguita l'azione Allow della regola (100)**


## NSG E – VNet 10.4.0.0/16, subnet 10.4.1.0/24

Inbound

| Prio        | Nome              | Source       | Dest | Port | Proto | Azione |
|-------------|-------------------|--------------|------|------|-------|--------|
| 100         | Allow-Backend     | 10.4.64.0/18 | Any  | 8080 | TCP   | Allow  |
| 200         | Deny-Backend-Rest | Any          | Any  | 8080 | TCP   | Deny   |
| 65000–65500 | Default           |              |      |      |       |        |

**Esercizio 14.** Inbound da 10.4.100.7, TCP 8080.
indirizzo IP sorgente rientra nel range della regola a priorità 100 che va da 10.4.64.0 a 10.4.127.255, inoltre anche la porta 8080 e il protocollo TCP corrispondono percui permessa la comunicazione tra le due VNet, **svolta l'azione allow della regola a priorità 100.**


**Esercizio 15.** Inbound da 10.4.70.5, TCP 80.
in questo esercizio valutando le regole in ordine di priorità, vengono escluse le prime due poichè non corrisponde la porta, la TCP 80 con quelle 8080 delle regole.
percui viene **eseguita la regola di default 65000 AllowVnetInBound** poichè la mia VNet è 10.4.0.0/16 il cui range va da 10.4.0.0 a 10.4.255.255.


**Esercizio 16.** Inbound da 203.0.113.50, TCP 8080.
considerando l'indirizzo IP sorgente viene da internet non fa parte della mia VNet, percui non viene applicata la regola a priorità 100, ma **viene applicata la regola a priorità 200**, quella successiva poichè corrispondono i campi Source con Any e la porta 8080 e protocollo TCP. 