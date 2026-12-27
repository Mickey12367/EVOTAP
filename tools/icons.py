from math import *
def circle(x,y,r,c):return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'
def rect(x,y,w,h,r,c):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{c}"/>'
def line(d,c,w):return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def shape(d,c):return f'<path d="{d}" fill="{c}" stroke="{c}" stroke-width="7" stroke-linejoin="round"/>'
for i,(c,t,p) in enumerate([
('#0184ff','#38d8ff',rect(11,29,78,59,13,'G')+line('M32 36V24A18 18 0 0 1 68 24V36','#003a96',10)),
('#ff6100','#ffba18',circle(50,65,23,'G')+circle(30,75,15,'G')+circle(70,75,15,'G')+''.join(circle(x,y,10,'G') for x,y in [(15,40),(36,20),(64,20),(85,40)])),
('#ffac00','#fff638',shape('M7 46L50 9L93 46H83V86H60V62H40V86H17V46Z','G')),
('#00a533','#5bf232',line('M10 80L39 49L56 65L88 23M65 24L88 22L87 45','G',17)),
('#7210db','#da77ff',''.join(rect(10,y,80,17,9,'G') for y in (14,41,68))),
('#ff1337','#ff7261',line('M50 32C-17 1 47 -5 50 32C53 -5 117 1 50 32','#e10a29',8)+rect(12,33,76,57,7,'white')+rect(6,30,88,21,5,'#ffefe9')+rect(40,30,20,60,2,'G')),
('#6220c6','#fe85ff',rect(13,5,74,89,37,'#cbc2ff')+rect(21,14,58,80,28,'G')+line('M77 62C66 95 17 74 31 44C43 18 80 37 63 57Q51 69 45 53','#ffcdff',6)),
('#abcfff','white',circle(50,50,35,'G')+''.join(f'<g transform="rotate({i*45} 50 50)">'+rect(41,4,18,18,4,'white')+'</g>' for i in range(8))+circle(50,50,16,'#132956')),
('#ffad65','#ffe6ab',circle(50,97,36,'#1581fa')+rect(18,18,64,59,18,'G')+circle(39,46,4,'black')+circle(61,46,4,'black')+line('M42 59Q50 68 58 59','#622119',4)+shape('M14 39L10 19L23 22L20 9L46 13L62 5L79 17L89 14L83 38L52 23Z','#623322'))
]):
 open(f'assets/icon{i}.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="192" height="192" viewBox="0 0 100 108"><defs><linearGradient id="g" x2="0" y2="1"><stop stop-color="{t}"/><stop offset="1" stop-color="{c}"/></linearGradient></defs><g transform="translate(0 6)" opacity=".55">{p.replace("G",c)}</g>{p.replace("G","url(#g)")}</svg>')
