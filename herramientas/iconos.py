# Genera los iconos originales de Delivery RD (SVG 64x64, blancos para teñir) y el icono de la app.
import os
d='game/assets/icons/'; os.makedirs(d,exist_ok=True)
S='fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"'
I={
'aviso':'<path d="M32 6 60 56H4z" fill="#fff"/><path d="M32 24v14M32 47v1" stroke="#0c2033" stroke-width="6" stroke-linecap="round"/>',
'paquete':'<path d="M8 20 32 8l24 12v26L32 58 8 46z" fill="#fff"/><path d="M8 20l24 12 24-12M32 32v26M20 14l24 12" fill="none" stroke="#0c2033" stroke-width="3.5"/>',
'comida':'<path d="M8 34h48c0 13-9 20-24 20S8 47 8 34z" fill="#fff"/><path d="M20 24c-4-6 4-8 0-15M32 24c-4-6 4-8 0-15M44 24c-4-6 4-8 0-15" '+S.replace('6"','4.5"')+'/>',
'colmado':'<path d="M8 10h48l4 14H4z" fill="#fff"/><path d="M10 28h44v28H10z" fill="#fff"/><path d="M16 34h14v22H16zM36 34h12v10H36z" fill="#0c2033"/>',
'medicina':'<path d="M24 6h16v18h18v16H40v18H24V40H6V24h18z" fill="#fff"/>',
'documento':'<path d="M12 4h28l12 12v44H12z" fill="#fff"/><path d="M20 26h24M20 36h24M20 46h15" stroke="#0c2033" stroke-width="4" stroke-linecap="round"/>',
'super':'<path d="M4 8h9l8 32h28l7-24H18" '+S+'/><circle cx="24" cy="53" r="5.5" fill="#fff"/><circle cx="46" cy="53" r="5.5" fill="#fff"/>',
'tecno':'<path d="M10 10h44v30H10z" fill="#fff"/><path d="M16 16h32v18H16z" fill="#0c2033"/><path d="M4 46h56l-5 9H9z" fill="#fff"/>',
'flor':'<g fill="#fff"><circle cx="32" cy="13" r="9"/><circle cx="46" cy="23" r="9"/><circle cx="41" cy="38" r="9"/><circle cx="23" cy="38" r="9"/><circle cx="18" cy="23" r="9"/></g><circle cx="32" cy="27" r="7" fill="#0c2033"/><path d="M32 44v17" '+S+'/>',
'oficina':'<path d="M10 6h28v54H10zM42 24h14v36H42z" fill="#fff"/><path d="M17 14h5M26 14h5M17 25h5M26 25h5M17 36h5M26 36h5M21 50h6M48 34h3M48 45h3" stroke="#0c2033" stroke-width="5"/>',
'estrella':'<path d="M32 4l8.6 18.4L60 25 45.800 38.800 49.500 59 32 49 14.500 59 18.200 38.800 4 25l19.400-2.600z" fill="#fff"/>',
'motor':'<path d="M14 22h28l8 8v20H20l-6-8z" fill="#fff"/><path d="M22 14h14M29 14v8M6 28v14M6 35h8M50 36h8" '+S.replace('6"','5"')+'/>',
'freno':'<circle cx="32" cy="32" r="26" fill="#fff"/><circle cx="32" cy="32" r="11" fill="#0c2033"/><g fill="#0c2033"><circle cx="32" cy="13" r="3"/><circle cx="32" cy="51" r="3"/><circle cx="13" cy="32" r="3"/><circle cx="51" cy="32" r="3"/></g>',
'goma':'<circle cx="32" cy="32" r="23" fill="none" stroke="#fff" stroke-width="11"/><circle cx="32" cy="32" r="7" fill="#fff"/>',
'resorte':'<path d="M16 8h32M18 18l28 6-28 8 28 8-28 8 28 6M16 58h32" '+S.replace('6"','5"')+'/>',
'gota':'<path d="M32 4c12 16 20 25 20 36a20 20 0 0 1-40 0C12 29 20 20 32 4z" fill="#fff"/>',
'escudo':'<path d="M32 4l24 8v18c0 16-10 25-24 30C18 55 8 46 8 30V12z" fill="#fff"/>',
'timon':'<circle cx="32" cy="32" r="24" fill="none" stroke="#fff" stroke-width="7"/><path d="M32 32v22M32 32 10 26M32 32l22-6" '+S+'/><circle cx="32" cy="32" r="7" fill="#fff"/>',
'reloj':'<circle cx="32" cy="34" r="25" fill="#fff"/><path d="M32 20v15l10 6" fill="none" stroke="#0c2033" stroke-width="5" stroke-linecap="round"/><path d="M25 4h14" '+S+'/>',
'copa':'<path d="M14 6h36c0 20-6 28-18 28S14 26 14 6z" fill="#fff"/><path d="M32 34v20M20 57h24" '+S+'/>',
'dinero':'<circle cx="32" cy="32" r="27" fill="#fff"/><path d="M41 22c-3-4-18-6-18 3 0 9 19 5 19 14 0 9-16 8-20 2M32 12v40" fill="none" stroke="#0c2033" stroke-width="5" stroke-linecap="round"/>',
'mapa':'<path d="M4 14l18-8 20 8 18-8v44l-18 8-20-8-18 8z" fill="#fff"/><path d="M22 6v44M42 14v44" stroke="#0c2033" stroke-width="4"/>',
'lluvia':'<path d="M16 38a12 12 0 1 1 3-23 15 15 0 0 1 28 5 9 9 0 0 1 1 18z" fill="#fff"/><path d="M20 46l-4 11M33 46l-4 11M46 46l-4 11" '+S.replace('6"','5"')+'/>',
'trafico':'<path d="M8 34l6-16h36l6 16v18H8z" fill="#fff"/><path d="M18 24h28l3 9H15z" fill="#0c2033"/><circle cx="18" cy="43" r="4" fill="#0c2033"/><circle cx="46" cy="43" r="4" fill="#0c2033"/><path d="M12 50h8v8h-8zM44 50h8v8h-8z" fill="#fff"/>',
'cono':'<path d="M26 6h12l12 42H14z" fill="#fff"/><path d="M22 24h20M18 38h28" stroke="#0c2033" stroke-width="5"/><path d="M6 50h52v8H6z" fill="#fff"/>',
'fiesta':'<path d="M6 58 20 20l24 24z" fill="#fff"/><path d="M34 18c0-8 8-6 8-13M46 32c6-6 8 2 14-4M44 20l8-8" '+S.replace('6"','4.5"')+'/>',
'candado':'<path d="M12 28h40v30H12z" fill="#fff"/><path d="M20 28V18a12 12 0 0 1 24 0v10" '+S+'/><circle cx="32" cy="42" r="5" fill="#0c2033"/>',
'semaforo':'<rect x="18" y="4" width="28" height="56" rx="8" fill="#fff"/><g fill="#0c2033"><circle cx="32" cy="16" r="6"/><circle cx="32" cy="32" r="6"/><circle cx="32" cy="48" r="6"/></g>',
'domino':'<rect x="16" y="3" width="32" height="58" rx="7" fill="#fff"/><path d="M20 32h24" stroke="#0c2033" stroke-width="3"/><g fill="#0c2033"><circle cx="25" cy="12" r="3.600"/><circle cx="39" cy="24" r="3.600"/><circle cx="32" cy="18" r="3.600"/><circle cx="25" cy="40" r="3.600"/><circle cx="39" cy="40" r="3.600"/><circle cx="25" cy="53" r="3.600"/><circle cx="39" cy="53" r="3.600"/></g>',
'contrato':'<path d="M10 4h36v38L34 60H10z" fill="#fff"/><path d="M18 18h20M18 28h20M17 46c4-8 6 4 9-1s4 0 6 0" fill="none" stroke="#0c2033" stroke-width="4" stroke-linecap="round"/>',
'mensaje':'<path d="M6 8h52v36H30L16 58V44H6z" fill="#fff"/><path d="M17 20h30M17 31h20" stroke="#0c2033" stroke-width="4.500" stroke-linecap="round"/>',
'perfil':'<circle cx="32" cy="20" r="14" fill="#fff"/><path d="M6 60c0-16 10-23 26-23s26 7 26 23z" fill="#fff"/>',
'historial':'<path d="M10 8h44v50l-7-6-7 6-8-6-8 6-7-6-7 6z" fill="#fff"/><path d="M20 21h24M20 33h24" stroke="#0c2033" stroke-width="4.500" stroke-linecap="round"/>',
'telefono':'<rect x="15" y="3" width="34" height="58" rx="8" fill="#fff"/><path d="M21 13h22v34H21z" fill="#0c2033"/><circle cx="32" cy="54" r="3" fill="#0c2033"/>',
'bocina':'<path d="M6 24h12L38 10v44L18 40H6z" fill="#fff"/><path d="M46 22c5 6 5 14 0 20M53 14c9 11 9 25 0 36" '+S.replace('6"','5"')+'/>',
'camara':'<path d="M6 18h12l6-8h16l6 8h12v36H6z" fill="#fff"/><circle cx="32" cy="35" r="11" fill="#0c2033"/><circle cx="32" cy="35" r="5" fill="#fff"/>',
'pausa':'<path d="M14 8h13v48H14zM37 8h13v48H37z" fill="#fff"/>',
'acelerar':'<path d="M32 6 56 32H42v26H22V32H8z" fill="#fff"/>',
'frenar':'<path d="M20 6h24l14 14v24L44 58H20L6 44V20z" fill="#fff"/><path d="M18 32h28" stroke="#0c2033" stroke-width="8" stroke-linecap="round"/>',
'izquierda':'<path d="M44 8 16 32l28 24z" fill="#fff"/>','derecha':'<path d="M20 8l28 24-28 24z" fill="#fff"/>',
'llave':'<path d="M44 5a16 16 0 0 0-17 21L6 47a8 8 0 0 0 11 11l21-21A16 16 0 0 0 59 20l-9 8-9-4-3-9z" fill="#fff"/>',
'ajustes':'<path d="M27 4h10l2 8 6 3 8-4 6 9-6 6v8l6 6-6 9-8-4-6 3-2 8H27l-2-8-6-3-8 4-6-9 6-6v-8l-6-6 6-9 8 4 6-3z" fill="#fff"/><circle cx="32" cy="30" r="9" fill="#0c2033"/>',
'casco':'<path d="M6 40C6 20 18 8 34 8s24 12 24 28v6H36l-4 12H12c-4 0-6-6-6-14z" fill="#fff"/><path d="M34 24h24v10H38z" fill="#0c2033"/>',
'mano':'<path d="M22 60 8 40c-3-5 3-9 7-5l5 5V12c0-7 9-7 9 0v16l1-2c1-5 8-4 8 1v3c2-4 8-3 8 2v3c2-3 8-2 8 3v10c0 7-6 12-10 12z" fill="#fff"/>',
'cerrar':'<path d="M12 12l40 40M52 12 12 52" fill="none" stroke="#fff" stroke-width="10" stroke-linecap="round"/>',
'check':'<path d="M8 34l16 16L56 14" fill="none" stroke="#fff" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/>',
'trofeo':'<path d="M16 6h32v14c0 12-6 20-16 20S16 32 16 20zM28 40h8v10h-8zM18 50h28v9H18z" fill="#fff"/><path d="M16 11H6c0 12 4 16 12 17M48 11h10c0 12-4 16-12 17" '+S.replace('6"','5"')+'/>',
'casa':'<path d="M32 6 4 32h8v26h40V32h8z" fill="#fff"/><path d="M26 38h12v20H26z" fill="#0c2033"/>',
'flecha':'<path d="M32 4l22 54-22-13L10 58z" fill="#fff"/>',
}
for k,v in I.items():
    open(d+k+'.svg','w',encoding='utf8',newline='\n').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">{v}</svg>\n')
# Icono: repartidor en moto dentro de un marcador de mapa
M='''<g transform="translate(216 206)"><path d="M0 178C-70 92-118 40-118-22a118 118 0 0 1 236 0C118 40 70 92 0 178z" fill="#fff3dc"/>
<circle cx="-56" cy="34" r="27" fill="#0c2033"/><circle cx="-56" cy="34" r="11" fill="#fff3dc"/><circle cx="58" cy="34" r="27" fill="#0c2033"/><circle cx="58" cy="34" r="11" fill="#fff3dc"/>
<path d="M-62 30 -34 4H24L34-26 58 34" fill="none" stroke="#ff5d4d" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M18-34h26" stroke="#0c2033" stroke-width="9" stroke-linecap="round"/>
<path d="M-92-46h44v44h-44z" fill="#ffc531"/><path d="M-76-46h12v44h-12z" fill="#ff9a2e"/>
<path d="M-24 2-10-44 8-40 20-28" fill="none" stroke="#14b8a6" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><circle cx="0" cy="-74" r="24" fill="#ff5d4d"/><path d="M4-82h24v13H8z" fill="#0c2033"/></g>'''
BG='<rect width="432" height="432" fill="#12a594"/><path d="M0 300 120 230 250 300 432 214V432H0z" fill="#0d7f83"/><circle cx="350" cy="92" r="42" fill="#ffc531"/>'
b='game/assets/brand/'; W=lambda n,s,vb,c:open(b+n,'w',encoding='utf8',newline='\n').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="{vb}">{c}</svg>\n')
W('icono.svg',192,'36 36 360 360',BG+M); W('frente.svg',432,'0 0 432 432',f'<g transform="translate(43 40) scale(.8)">{M}</g>'); W('fondo.svg',432,'0 0 432 432',BG)
import re
W('mono.svg',432,'0 0 432 432','<g transform="translate(43 40) scale(.8)">'+re.sub(r'#(ff5d4d|14b8a6|ffc531|ff9a2e|0c2033)','#fff',M).replace('fill="#fff3dc"/>\n<circle','fill="none" stroke="#fff" stroke-width="14"/>\n<circle',1)+'</g>')
