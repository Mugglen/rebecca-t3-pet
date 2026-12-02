# 橘福福桌宠资产

内置 imagegen 根据[米哈游官方参考](../../../references/ju-fufu/INDEX.md)和现有瑞贝卡图集绘制橘福福。六格依次是盘腿待机、转动虎威爆米花炉、抬爪提醒、举爪庆祝、抱臂犯愁和抱尾睡着。工作动画里手掌转动炉盖，两粒爆米花先后弹起。

| 状态 | 图中表现 |
| --- | --- |
| 待机 | 盘腿把护爪搭在膝盖上，轻轻微笑，系着蓝蝴蝶结的条纹尾巴翘在身后。 |
| 工作 | 坐着低头盯住虎威的炉盖，一手扶稳、一手摇动把手，动画中有爆米花弹起。 |
| 提醒 | 两耳竖起，露出小虎牙，一只虎爪高高招手，粉色肉垫朝向使用者。 |
| 完成 | 闭眼咧嘴笑，双爪举过肩膀，一副小师姐刚办成大事的得意模样。 |
| 错误 | 双臂抱胸，脸颊鼓起，圆虎耳压低，想摆威风却有点懊恼。 |
| 离线 | 盘腿闭眼，低下头抱住蓬松的虎尾，把尾巴当作枕头。 |

## 交付文件

| 文件 | 用途 |
| --- | --- |
| [atlas.png](atlas.png) | 1536 × 1024 RGBA，3 列 × 2 行，每格 512 × 512 |
| [working-sheet.png](working-sheet.png) | 六帧工作动画的 RGBA 原帧，按同一网格排列 |
| [working.gif](working.gif) | 512 × 512 全画幅帧，6 帧，每帧 140 毫秒，循环时长 840 毫秒 |

分格打包以 alpha ≥ 128 的轮廓确定底边和中心，统一底边为格内第 492 行（下界，不含该行），横向中心为 256。将 alpha 低于 8/255 的近透明像素归零，保留边缘的其他半透明像素。静态工作格直接取动画的首帧。GIF 使用同一组原帧，按项目工具的 128/255 阈值转换成单比特透明。以下命令从项目根目录重新生成 GIF。

```powershell
python .\scripts\Build-CharacterGif.py --sheet .\assets\characters\ju-fufu\working-sheet.png --output .\assets\characters\ju-fufu\working.gif --delay-ms 140
```

## 验证

Pillow 逐帧核对 GIF 与工作原帧在阈值 128 下的透明遮罩，六帧一致。六个画幅的 RGBA 内容哈希互不相同。Windows WPF 的 `GifBitmapDecoder` 也读出六帧，每帧 512 × 512，延时为 14 个百分之一秒。已在浅色底上核对人物外轮廓，以及工作态的摇柄和虎威位置。

| 文件 | SHA-256 |
| --- | --- |
| atlas.png | `7bd30a007b76d000d8b7519a37b5148e2dae5dd16fc062886038c145edfd7e9e` |
| working-sheet.png | `1c4ce8fda51cf9c7560facd4545b76a0c92ac6a7636964609b8237546a28345f` |
| working.gif | `bc55b9a337023d77a714b6004c5db1d62e38540af5db98c74bede6c258b2bbc6` |

## 六状态图提示词

输入按顺序为米哈游角色全身立绘和瑞贝卡六格图集。

```text
Use case: style-transfer. Create a professional transparent desktop-pet game sprite atlas. Edit the supplied full-body Ju Fufu official character artwork into six distinct chibi poses of Ju Fufu from Zenless Zone Zero. First reference fixes character identity, costume and Hu Wei (her small metal popcorn cauldron with tiger face). Second reference is the existing Rebecca desktop pet atlas, for chibi proportional design, clean thin dark outlines, polished full-colour 2D anime cel shading and exactly three columns/two rows of equal square cells. Do not use Rebecca's colors or cybernetics. Raster art, intended 1536 by 1024. Six isolated full bodies of the SAME Ju Fufu in 3x2 equal grid, no borders or captions. Same face and 2.5-head chibi body at all times. Identity: lime green eyes, warm golden bob with blunt bangs and dark tiger stripes at the temples, white cheek-length inner side locks, two small ROUND tiger ears with black rims and white tufts, longer gold-and-white layered hair behind, ONE plush orange striped upright tail with navy bow. Compact grey collared martial-arts shirt, navy high-waist shorts with small red ties and gold motifs, small wooden pendant on yellow cord, fingerless tiger paw gauntlets, white socks, navy sneakers and golden laces. Readable confident cheerful tiger, not fox or cat. No text. Top left: relaxed cross-legged seated idle, little knowing smile, hands resting on knees. Top middle: cross-legged seated, both hands busy turning a small lid/crank on Hu Wei the round grey-and-brass tiger-faced popcorn maker at her right knee, eyes focused on it, face visible. Top right: standing waving a paw alertly with lifted ears. Bottom left: celebrating with both paws up, broad joyful grin. Bottom center: arms folded, embarrassed frustrated little pout, lowered ears. Bottom right: quietly sitting asleep, eyes shut, hugging her curled tail, head dipping. No floor, shadows, aura, illustrations behind, text, watermark, labels, decorations, dividers, checkerboards, contact-sheet backgrounds or card frames. Genuine RGBA transparent pixels everywhere outside each distinct cutout, including between limbs. Reserve at least 8 percent padding all around the subject in each cell. Identical foot baseline about 92 percent from each cell top, seated heads proportionally lower than standing heads. Complete ears, toes, tails and Hu Wei, nothing crosses cell boundaries.
```

## 工作动画图提示词

输入为初次生成的六态源图中上排中格的工作坐姿。

```text
Use case: precise-object-edit. Convert the supplied single square transparent Ju Fufu seated working pose into ONE registered six-frame hand-crank animation sprite sheet. A 1536 by 1024 landscape transparent RGBA PNG, exactly three columns by two rows, each equal square cell is a complete separate animation cel read left to right then down. This is the SAME seated full-body girl and the SAME round grey tiger-faced brass-trimmed popcorn cauldron Hu Wei, ONE cauldron per cell on viewer right. Preserve the exact original sprite's hairstyle, proportions, yellow bangs with brown tiger stripes, the white-tipped long hair, round tiger ears, navy bow on a single curled tiger tail, green eyes, grey uniform, shorts, sneakers and value grouping. Do not add any other prop. Copy the source's padding, size, camera, clothing, colors and angle. Keep the girl's head and eyes fixed, same framing and nearly identical outer silhouette throughout, bottom of sneakers at y=490/512, top of ears near y=65. The sole action is turning the little brass crank on the popcorn cauldron with the girl's left hand (at viewer right), other hand gently stabilizing the lid. Very readable cyclic action: first hand at left, then up-left, then up-right, right, down-right, down-left; arm and wrist follow a short ellipse. A couple of tiny cream popcorn kernels gently lift directly above the lid in frames 3 to 5 and settle in frame 6; keep them below her face and away from transparent cell borders. Stable prop placement and face, natural elbow/wrist articulation, modest desktop-friendly illustration. One pose per cell, entire body, ample margins; no elements touch cell edges or cross cells. No on-screen text, panels, lines, floor, background colors, texture, haze, aura, watermark, drop shadows or numbered frames. Real RGBA alpha on the canvas, clear transparent space between all six character cutouts. Original facial likeness and readable hand action are crucial.
```
