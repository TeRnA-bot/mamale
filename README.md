# Alchemiczna Wieża Chciwości

Projekt Godot 4.8 — platformówka 2D z fizyką w stylu Jump King i hazardem kościanym w realiach wiktoriańskiej rewolucji przemysłowej.

## Aktualny etap: Krok 1 — fizyka 2D
- Postać CharacterBody2D z ładowanym skokiem.
- Ruch A/D lub strzałkami.
- Przytrzymaj Spację (do 0,7 s), a następnie puść, aby skoczyć.
- Brak korekty kierunku w powietrzu.
- Odbicie od pionowych ścian.
- Ogłuszenie po upadku z wysokości większej niż dwa piętra.
- Kamera podąża za postacią.
- Testowy wycinek ceglanej wieży.

## Uruchomienie
1. Otwórz Godot 4.8.
2. Zaimportuj project.godot.
3. Uruchom projekt klawiszem F5.

## Struktura
- core/enums.gd — enumy faz gry, stanów postaci i kości.
- entities/player.gd — kontroler fizyki.
- entities/player.tscn — scena gracza z kamerą i kolizją.
- main.gd / main.tscn — testowy poziom i HUD.

## Następne etapy
Zielony Roztwór, kości wiktoriańskie, 50-piętrowa wieża, Warsztat, zapis JSON, shadery i proceduralne audio.
