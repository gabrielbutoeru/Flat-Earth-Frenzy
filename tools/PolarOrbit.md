# Polar Orbit

## Costruire in Godot

Apri una scena 3D e trascina dal pannello FileSystem uno dei file di `res://assets/polar_orbit/modules/`. Ogni pezzo include la collisione. I due prefissi sono Polar per il ghiaccio e Orbit per lo spazio.

| Modulo | Uso |
| --- | --- |
| Bank | Isola larga 10 m. L’origine è al centro del piano calpestabile. |
| Disc | Isolotto circolare di 6 m di diametro. |
| Bridge | Ponte di 5 × 8 m. L’origine è al centro del piano. |
| Ramp | Rampa di 5 × 8 m. Parte dall’origine e sale di 1,5 m verso −Z. |
| Lift | Ascensore che sale di 2,8 m e torna alla base. |
| Shuttle | Navetta che si sposta di 3,5 m verso +X e ritorna. |

Per cambiare la corsa, abilita i figli modificabili dell’istanza, seleziona Shuttle e modifica Offset e Duration. I GLB in `assets/polar_orbit` sono elementi visivi senza collisioni. Puoi usarli per la scenografia. Il piano superiore dei moduli percorribili è a quota locale zero.

Apri `levels/level_02.tscn`, `level_04.tscn` o `level_09.tscn` e premi F6 per provare il percorso. Le geometrie sono ordinate per introduzione, sviluppo, svolta e conclusione. I nodi Traverse in Gameplay vincolano il movimento sul piano laterale. Scenery contiene i fondali.

## Texture e modelli

Il sorgente `tools/blender_sources/PolarOrbit.blend` contiene i 21 modelli polari e spaziali e 9 oggetti del teatro di posa, con una copia incorporata della texture. In Blender usa l'anteprima materiali. La mappa UV Atlas collega ogni superficie a un riquadro di `assets/polar_orbit/PolarAtlas.png` (4096 × 2048). I colori Pigment modulano la texture.

| Riga | Prima | Seconda | Terza | Quarta |
| --- | --- | --- | --- | --- |
| Superiore | Neve | Pista orbitale | Ghiaccio | Basalto |
| Inferiore | Passerella | Vetro | Fasce planetarie | Smalto |

Puoi ridipingere il PNG mantenendo la griglia 4 × 2 e i 20 pixel di bordo per riquadro. Godot aggiorna il materiale condiviso. Per cambiare la copia incorporata in Blender ricarica anche lì l’immagine. I GLB da soli contengono le UV e i colori. Mantieni i file .import e `tools/polar_materials.gd` per applicare la texture esterna in Godot.

## Studio 51

Avvia `levels/level_10.tscn` con F6. Per modificare la scenografia apri `levels/soundstage.tscn` e i gruppi TeatroA, TeatroB e GiunglaDiScena. Gli oggetti in `assets/soundstage` servono da scenografia. La prima zona laterale inquadra il set dell’allunaggio. Il sollevamento della controfigura, i cavi e le battute sono in `levels/soundstage.gd`. Il percorso, i checkpoint, le pedane e l’avvio della musica al ciak restano nella scena del livello.

## Rigenerare solo se necessario

I file sono pronti. I comandi seguenti sovrascrivono le modifiche manuali agli output indicati. Eseguili dalla radice del progetto dopo aver salvato a parte le scene o i modelli modificati.

- `blender --background --factory-startup --python-exit-code 1 --python tools/polar_orbit.py -- .` ricrea il file Blender, i GLB e il PNG tramite `polar_atlas.py` e `studio_props.py` usando Blender 4.4. Riapri Godot per aggiornare le importazioni.
- `python tools/soundstage.py` ricrea la scenografia del livello 10 conservando i sostegni e le cornici di `levels/temple_landscape.tscn`.
- `python tools/polar_courses.py` ricrea le scene 02, 04 e 09 e i 12 moduli. Le scene dei livelli contengono le proprie varianti dimensionate con collisioni adattate. Le istanze dei moduli di libreria si possono aggiungere alle scene a mano.

