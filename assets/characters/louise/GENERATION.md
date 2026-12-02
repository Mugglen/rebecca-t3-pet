# 露易丝 · 运行美术

露易丝的学院制服、披风领扣和卷发参考了动画设定稿，持杖托书的姿势参考了原作第三卷和黏土人 2.0。完整来源见[本地参考图库](../../../references/louise/index.html)。运行图片由内置 ImageGen 生成。

| 文件 | 在桌宠中的用途 |
| --- | --- |
| [atlas.png](atlas.png) | 第一排为双手搭膝待机、低眉持杖读书、叉腰指向面前催促。第二排为抱紧书本、红着脸抬下巴偷笑的完成姿势，抱臂鼓脸的错误姿势，以及闭眼垂下魔杖的离线姿势。 |
| [working.gif](working.gif) | 露易丝持杖读书，杖尖从书页上划过后收回。6 帧，每帧 140 ms。 |
| [working-sheet.png](working-sheet.png) | 工作动画的六帧透明 PNG 源图。按行读取，第一帧同时用作暂停时的静态工作图。 |

两张 PNG 均为 1536 × 1024 RGBA，每格 512 × 512。封装时将低于 8/255 的背景透明度清零，按角色轮廓居中，坐姿与站姿分别预留上方空间，统一底部锚点。GIF 用项目现有编码器导出，保留每帧的完整画面与 1 位透明通道。

在仓库根目录用安装了 Pillow 的 Python 可重建工作动画。

```powershell
python scripts/Build-CharacterGif.py --sheet assets/characters/louise/working-sheet.png --output assets/characters/louise/working.gif --delay-ms 140
```

## 生成提示词

最终版的提醒和完成两格取自单独的人设修订，把露易丝先逞强、后害羞的表情做进动作。修订时使用的提示词如下。

> Edit the provided six-pose chibi sprite sheet of Louise from The Familiar of Zero. Same exact cel shading, hair color, proportions, face, gold cloak clasp, clothes, poses/positions of other cells. Retain 3 columns × 2 rows, transparent background. In ONLY the TOP RIGHT and BOTTOM LEFT cells, replace generic expressions with Louise's distinctive prickly aristocratic tsundere body language. TOP RIGHT, user attention: she stands leaning forward a little, one hand planted on her hip and points a finger toward the viewer with her other hand as if calling 'Saito!', eyebrows drawn downward, mouth open, billowing pink hair, no text. BOTTOM LEFT, task success: standing slightly turned away, chin raised, cheeks visibly rosy, half-lidded eyes glancing sideways, trying hard to suppress a tiny proud smile; she hugs her folded violet spellbook closely to her chest with BOTH hands. Her proud and embarrassed gesture is gentle and endearing. Make both poses easy to distinguish even as tiny icons. Retain FULL entire body with clear safe transparent margin all sides, same feet baseline, no shadows, text, scenery, graphical emotion marks or panels. Absolute true transparent alpha for the whole sheet. All other cells unchanged.

第一张为六状态图集。

> Create a polished 2D transparent desktop pet sprite atlas of Louise Françoise le Blanc de la Vallière from The Familiar of Zero. Exactly 3 columns by 2 rows, six cells in a landscape 3:2 PNG, one complete, centered, isolated super-deformed chibi Louise per cell, consistent kawaii TV-anime cel shading with expressive garnet eyes and clean dark outlines visible at desktop icon size. Long loose strawberry pink wavy hair, divided forehead bangs, pointed wavy side locks, white buttoned blouse, short black pleated skirt, dark thigh highs and little dark shoes, flowing charcoal-navy Tristain academy cape with plum lining and the distinctive little round gold clasp, plain slender brown magic wand. Proud but endearing tsundere schoolgirl fully dressed. Row 1: (1) quietly sitting with her legs tucked and hands in lap, soft little smile; (2) sitting looking down at an open small violet spellbook holding a wand over it in concentration; (3) standing, raises one hand calling for attention. Row 2: (4) pleased triumphant eyes closed, wand lifted; (5) annoyed frown, arms folded, puffed cheeks; (6) tired with eyes closed, lowered wand. Preserve identity, eye and hair color, costume, scale across cells. Safe clear empty margins all sides inside every single cell, no dividers, no text, no lettering, no logo, no floor plane, no atmospheric background or drop shadow, no sticker border. True transparent alpha; every opaque shape belongs to a character or a held prop. Balanced clean cel shading harmonizing with a polished chibi anime desktop pet.

第二张以首张的工作格为参考生成工作动画。

> Use the supplied seated Louise illustration as the exact character, silhouette, palette and pose reference for a sprite ANIMATION. Produce a wide 1536x1024 transparent PNG animation sheet with exactly 3 columns × 2 rows, six 512x512 cells, each holding the same full-body chibi Louise kneeling and reading the same open violet spellbook. Her long pink hair, bangs, eyes, gold brooch, dark cape, closed knees, shoes and the badge and trim on the book stay perfectly registered; consistent head, hands, cape and book size for animation. All six bodies stay centered in their own cells with transparent safe margins of 8 percent and matching floor baselines; no grid or labels. Hand-drawn 2D anime cels. Working loop: Louise uses the short wand in her right hand like a pointer to slowly trace an arc over the page, moving her wrist a few pixels, rising gently in frames 2 and 3, then returning in frames 4–6, with one tiny warm-gold glint just above the page at the middle of the loop. Only her forearm, wand and glint visibly change; no page turning, head bob, new outfit or different viewing angle. Exact real transparent alpha outside her silhouette, no shadows, color wash, frame panels, text, graphic backgrounds or rendered checkerboard. Match the serene concentration, knees tucked and soft cel shading of the reference.
