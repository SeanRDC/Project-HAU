from PIL import Image
src=Image.open('sasha_spritesheet.png').convert('RGBA')
M={
 (252,220,170):(194,193,195),  # cream highlight
 (250,196,130):(149,148,154),  # base light fur
 (246,164,86):(129,128,135),   # mid
 (236,132,56):(112,112,119),
 (212,98,36):(96,95,103),
 (170,64,24):(79,78,87),
 (140,70,44):(70,69,79),
 (126,52,30):(59,59,68),
 (108,50,32):(52,51,61),
 (92,40,30):(43,42,52),        # outline (Nonox 44,43,52 -> a bit lighter)
 (240,150,140):(240,160,172),  # blush
 (170,60,64):(196,110,128),    # nose / mouth
 (170,164,78):(110,206,224),   # iris (light cyan)
 (214,206,118):(170,236,244),  # iris highlight
 (46,34,28):(28,40,56),        # pupil
 (52,38,30):(34,44,58),
 (255,250,236):(255,255,255),  # eye glint
}
px=src.load(); W,H=src.size; miss=set()
for y in range(H):
  for x in range(W):
    r,g,b,a=px[x,y]
    if a==0: continue
    if (r,g,b) in M: px[x,y]=M[(r,g,b)]+(a,)
    else: miss.add((r,g,b))
print('unmapped',miss)
src.save('lenox_spritesheet.png')
z=src.resize((W*4,H*4),Image.NEAREST); bg=Image.new('RGBA',z.size,(92,120,96,255)); bg.alpha_composite(z); bg.save('preview4x.png')
