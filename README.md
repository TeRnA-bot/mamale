# Płonąca Wieża Chciwości

Prototyp gry typu push-your-luck roguelike przygotowany w **Godot 4.8** na podstawie dostarczonej specyfikacji.

## Uruchomienie
1. Otwórz Godot 4.8.
2. Wybierz **Import** i wskaż plik `project.godot`.
3. Uruchom projekt klawiszem F6/F5 lub przyciskiem Play.

## Sterowanie
- Kliknięcie kości lub klawisze 1–5: blokada/odblokowanie.
- Spacja: przerzut niezablokowanych kości.
- W: wspinaczka po spełnieniu warunku.
- Q: ciekły azot (koszt 60 złota z kieszeni).
- R: restart podejścia.

## Zasady prototypu
Pięć kości (3 kamienne, 1 złota, 1 ognista), 20 pięter, rosnąca lawa, czaszki i specjalne ścianki, balkony, złoto oraz sklep po podejściu. To grywalny fundament MVP; część rozbudowanych elementów z dokumentu (pełna meta-progresja, proceduralne audio, shadery, osobny GameEngine/FSM i animacje) pozostaje do dalszej implementacji.

## Projekt
- `main.tscn` — scena startowa.
- `main.gd` — logika prototypu i interfejs.
- `project.godot` — konfiguracja projektu.
