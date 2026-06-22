# Run & Reload

FPS survival em Godot 3.5 com foco em combate rápido, ondas de inimigos, progressão por score e armamento modular.

O projeto está estruturado para um loop curto e direto:

1. sobreviva às waves;
2. elimine mechas inimigos;
3. colete loot;
4. troque de arma e escale sua eficiência;
5. resista o máximo possível.

## Status Atual

O jogo já possui uma base jogável com:

- movimento FPS;
- mouse look;
- sprint;
- pulo;
- vida do jogador;
- game over;
- score;
- waves;
- spawn de inimigos;
- múltiplos tipos de inimigos;
- animações de idle, run, attack, hit receive e death;
- sistema de armas com hitscan;
- troca de armas;
- Leela com tiro de projétil;
- recoil;
- muzzle flash;
- sons de tiro;
- footsteps;
- HUD mais completa;
- loot básico;
- mapa protótipo sci-fi.

## Características Principais

### Combate

- Armas com disparo hitscan.
- Inimigos com perfis diferentes.
- Leela com disparo à distância.
- Feedback sonoro e visual de tiro e impacto.

### Progressão

- Waves crescentes.
- Escalonamento de inimigos por wave.
- Score por inimigo derrotado.
- Loot com ammo, vida, armas e buffs.

### Interface

- HUD com arma atual, munição, vida, score, wave, tempo, inimigos vivos e buff ativo.
- Tela de game over.

## Controles

- `W`, `A`, `S`, `D`: mover.
- `Mouse`: olhar.
- `Shift`: sprint.
- `Space`: pulo.
- `Left Mouse`: atirar.
- `Scroll do mouse`: trocar de arma.
- `1` a `4`: selecionar armas diretamente.
- `R`: reiniciar após game over.
- `Esc`: liberar o mouse.

## Armas

O sistema atual trabalha com quatro perfis ativos:

- `AR1`
- `SMG`
- `Shotgun`
- `Sniper`

Notas:

- a `Shotgun` usa o modelo `Pistol_1` como visual provisório;
- o sistema já preserva munição por arma ao alternar entre elas;
- buffs temporários podem afetar dano e cadência.

## Inimigos

O jogo possui quatro tipos de mecha:

- `Stan`
- `Mike`
- `George`
- `Leela`

Comportamentos atuais:

- os três primeiros são focados em combate corpo a corpo;
- `Leela` usa disparos de projétil;
- todos possuem animações e scaling por wave;
- a reação ao dano foi ajustada para não travar a locomoção quando o jogador usa armas automáticas.

## Loot

O loot atual gera quatro categorias:

- `ammo`
- `health`
- `weapon`
- `buff`

### Buffs

Os buffs atuais afetam:

- dano;
- cadência de tiro.

O HUD exibe o buff ativo e o tempo restante.

## HUD

Componentes atuais da interface:

- `AmmoLabel`
- `HealthLabel`
- `ScoreLabel`
- `TimeLabel`
- `WaveLabel`
- `EnemiesAliveLabel`
- `BuffLabel`
- `GameOverLabel`
- crosshair central

## Estrutura do Projeto

- `scenes/`: cenas principais do jogo.
- `scenes/weapons/`: cena do conjunto visual das armas.
- `scr/`: scripts principais de gameplay, HUD, inimigos, loot e armas.
- `assets/`: modelos, sons e texturas.
- `addons/`: assets importados para mapa e props sci-fi.

## Código Principal

- [`scr/Player.gd`](scr/Player.gd): movimento, câmera, vida, armas e loot.
- [`scr/WeaponBase.gd`](scr/WeaponBase.gd): disparo, troca de armas, recoil e buffs.
- [`scr/Enemy.gd`](scr/Enemy.gd): IA, ataque, dano e loot drop.
- [`scr/EnemyManager.gd`](scr/EnemyManager.gd): waves e spawn.
- [`scr/LootManager.gd`](scr/LootManager.gd): geração dos drops.
- [`scr/LootPickup.gd`](scr/LootPickup.gd): coleta do loot.
- [`scr/HUDStyle.gd`](scr/HUDStyle.gd): padrão visual das labels.

## Observações Técnicas

- Projeto desenvolvido em Godot 3.5.
- O fluxo atual é focado em gameplay, não em menus ou save system.
- O mapa ainda é um protótipo funcional e deve ser expandido com cobertura, iluminação e leitura de arena.
- O sistema de loot e buffs já está integrado ao combate, mas ainda pode ser refinado em balanceamento.

## Roadmap Natural

- menu principal;
- pause menu;
- configurações;
- tela de vitória;
- refinamento do mapa;
- mais tipos de loot;
- shotgun com pellets;
- sniper com zoom;
- polimento de VFX e impactos.

## Créditos e Referências de Assets

### Modelos e packs

- Quaternius Animated Mech Pack: [https://quaternius.com/packs/animatedmech.html](https://quaternius.com/packs/animatedmech.html) - licença indicada na página: CC0.
- Quaternius Sci-Fi Modular Gun Pack: [https://quaternius.com/packs/scifimodularguns.html](https://quaternius.com/packs/scifimodularguns.html) - licença indicada na página: CC0.
- Godot Asset Library entry 1671: [https://godotengine.org/asset-library/asset/1671?utm_source=chatgpt.com](https://godotengine.org/asset-library/asset/1671?utm_source=chatgpt.com) - consulte a página original para os termos exatos de uso.

### Efeitos sonoros

- Dying Robot: [https://soundbible.com/1361-Dying-Robot.html](https://soundbible.com/1361-Dying-Robot.html) - licença indicada na página: Public Domain.
- Footstep on Metal 3: [https://www.sfxlibrary.com/sound/19/footstep+on+metal+3/](https://www.sfxlibrary.com/sound/19/footstep+on+metal+3/) - fonte gratuita, consulte a página do asset para os termos exatos.
- M4A1 Single: [https://soundcloud.com/tchan5158/m4a1-single-kibblesbob-8540445](https://soundcloud.com/tchan5158/m4a1-single-kibblesbob-8540445) - referência original do áudio, consulte a página do autor para os termos exatos de uso.
- Big Robot Footstep 002: [https://pixabay.com/sound-effects/film-special-effects-big-robot-footstep-002-331037/](https://pixabay.com/sound-effects/film-special-effects-big-robot-footstep-002-331037/) - licença indicada na página: Pixabay Content License.
- Big Robot Footstep 015: [https://pixabay.com/sound-effects/film-special-effects-big-robot-footstep-015-445103/](https://pixabay.com/sound-effects/film-special-effects-big-robot-footstep-015-445103/) - licença indicada na página: Pixabay Content License.
- Big Robot Footstep 016: [https://pixabay.com/sound-effects/film-special-effects-big-robot-footstep-016-445102/](https://pixabay.com/sound-effects/film-special-effects-big-robot-footstep-016-445102/) - licença indicada na página: Pixabay Content License.
- Empty Gun Shot: [https://pixabay.com/sound-effects/film-special-effects-empty-gun-shot-6209/](https://pixabay.com/sound-effects/film-special-effects-empty-gun-shot-6209/) - licença indicada na página: Pixabay Content License.
- Bullet Hit Metal: [https://pixabay.com/sound-effects/film-special-effects-bullet-hit-metal-84818/](https://pixabay.com/sound-effects/film-special-effects-bullet-hit-metal-84818/) - licença indicada na página: Pixabay Content License.

## Licenças

Os assets de terceiros seguem as licenças declaradas em suas páginas originais. Antes de redistribuir o projeto, valide novamente cada referência e as obrigações de atribuição correspondentes.
