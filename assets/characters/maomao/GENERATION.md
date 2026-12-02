# 猫猫桌宠美术

猫猫穿动画日常造型的绿色交领上衣与酒红长裙。正面雀斑、蓝紫眼睛、淡紫色发带和成对的串珠发束沿用[动画官网立绘和黏土人参考](../../../references/maomao/index.html)。

| 状态 | 动作 |
| --- | --- |
| idle | 跪坐，双手在膝前轻搭 |
| working | 跪坐，扶住药臼、循环研磨药草 |
| attention | 站立竖起食指，示意有新发现 |
| success | 笑着举起药叶 |
| error | 交叠袖口，皱眉审视 |
| offline | 坐着闭眼打盹 |

## 运行素材与重建

内置 imagegen 生成两张透明图集。[atlas.png](atlas.png) 是原始 1536 × 1024 RGBA 六状态图集。按行优先从左到右取 512 × 512 格。以其第一行中格生成研药的六个连续动作。将生成动画的每格统一以 Lanczos 重采样至 502 × 502，再放入 512 × 512 透明格的 (17, 33) 处，使发带与裙摆和静态工作图对齐。[working-sheet.png](working-sheet.png) 是已对齐的六帧重建输入。

交付的 GIF 由 Pillow 逐帧独立量化生成。项目根目录运行下列命令，可从图集等效重建 [working.gif](working.gif)。将输出路径改成新文件即可直接比较。GIF 每帧 160 毫秒，完整循环 960 毫秒。每帧单独覆盖 512 × 512，处置模式 2，透明调色板索引为 0。PNG 保留边缘的半透明，GIF 二值透明度按 128 阈值转换。

```powershell
python .\scripts\Build-CharacterGif.py --sheet .\assets\characters\maomao\working-sheet.png --output .\assets\characters\maomao\working.gif --delay-ms 160
```

## 六状态图集提示词

参考图按顺序为动画第二季猫猫立绘、Good Smile 猫猫持药草和碗的产品照，以及本项目瑞贝卡原有六格图集。

```text
Create a production desktop-pet sprite atlas, a wide 1536 by 1024 RGBA PNG with TRUE transparent background, 3 equal columns and 2 equal rows, 512×512 square cells. Each of the six cells contains exactly one complete full-body illustration of Maomao from The Apothecary Diaries (Kusuriya no Hitorigoto). The first reference image is her official character and costume, the second reference is just a head/body proportion guide, and the last sprite sheet reference is technical style/layout only: match its clean hand-drawn anime cel-shaded finish, bold ink outline, simple shapes, and lively readable eyes. Make Maomao herself visually distinct: near-black deep teal-green hair, neat eyebrow-length blunt bangs, hair pulled back into a short back tie/top knot with tiny lavender bow, two narrow separate face-framing sidelocks tied with pink and light teal beads. Indigo-blue eyes, warm ivory skin, little freckles crossing nose and upper cheeks. Wear her modest classic sage green cross-collar blouse, white inner collar/darker green edging, pale yellow-green cuffs, ankle-length plum/burgundy skirt, dark teal cloth slippers. No animal ears. Identical design in all six frames, two-and-a-half-heads-tall proportions, same head size, solid clean local colors, no glow, no shadows on the ground or pasted white outline. Specify six distinct state poses in reading order. TOP LEFT idle: seated with knees tucked comfortably under her long skirt, hands relaxed in lap, quietly curious half smile. TOP MIDDLE working: same seated pose and 3/4 front angle; a single small ivory ceramic mortar with two green leaves rests on her lap, left hand stabilizes bowl, right hand holds short wooden pestle angled down into the bowl, focused analytical expression. TOP RIGHT attention: standing, index finger raised by cheek, eyebrows raised as if she noticed a clue. BOTTOM LEFT success: standing, smiling brightly, holding up a single fresh leaf in triumph. BOTTOM MIDDLE error: standing, folded arms within green sleeves and a distinctly skeptical annoyed frown. BOTTOM RIGHT offline: seated, nodding off, eyes closed, hands tucked into sleeves. Keep skull size, proportions, costume, camera distance consistent. Each separate silhouette entirely contained in its own square, including sleeves, props, knots, hair and shoes, with generous transparent gutters and at least 28 px clear around frame sides. Horizontally centre figures in their cells, bottom baseline consistently about 94% down in each cell. Seated poses naturally shorter. No scenery, grid, panels, captions, numerals, lettering, UI glyphs, floor, hats, medallions, extra people, watermark, plastic 3-D texture, or decorative background. The bowl and herb are her medieval apothecary equipment.
```

## 研药动作提示词

参照图为六状态图集的第二格，裁切区域是 (512, 0) 至 (1024, 512)。

```text
Use case: precise character-preserving animation. The one image is the exact on-model reference for every frame: the existing working-state sprite of Maomao, kneeling with a ceramic mortar of green leaves and a small light brown wooden pestle. Produce one transparent RGBA sprite sheet of exactly SIX full-body frames, 1536x1024 with a 3-column by 2-row grid of 512x512 invisible, equal cells. Maintain the supplied sprite's exact art direction, soft cel shading, dark ink linework, scale, bowl, body shape, costume colors, face, freckles, iris, green top, burgundy pooled skirt, dark green blunt fringe, side strands and beads and purple bow. Do not change character or angle. Every frame shows the same kneeling posture from the same three-quarter-front viewpoint with the SAME small ivory mortar on her lap secured by the hand at image right. Animate her OTHER hand on image left holding the wooden pestle (visible connected hand, knuckles, wrist and cuff), grinding herbs inside the bowl. The motion is six sequential phases of one small clockwise stir. Stage 1: handle upright with hand high toward left edge of bowl; stage 2: elbow eases forward, handle tipped to middle; stage 3: wrist pushes right, handle visibly tilted other way; stage 4: hand dips, pressing down and crushing leaves; stage 5: hand draws back and left; stage 6: lifting back toward the initial pose. Make the movement of the handle and right hand on the left side of the image readable at small size with approximately 18-28 pixel hand travel and 15 degrees of wood handle rotation. Head, bow, face, skirt hem, knees, anchoring hand and bowl should be as identical as possible throughout. Keep eyes focused on the herbs in each phase. No extra hands or objects, no steam, no gesture lines, no symbols. Point the pestle down and keep its tip inside the bowl in all six frames. Use the same overall character boundaries as reference, fully contained and centered in each cell, seated baseline at about 96% of cell height, hair bow about 10% down. Give each frame a safety margin and transparent gutters between all cells; keep all pixels outside the silhouettes genuinely transparent with no background, vignette, shadow, grid lines, text, captions, watermarks or matte.
```
