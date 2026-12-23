"""두 그림(색, 결)을 게임이 읽는 webp로: pictures.py <나갈 폴더>"""
import cv2, sys
from place import O
for a,b in (('col1','rhino_skin'),('nrm1','rhino_bump')): cv2.imwrite(sys.argv[1]+'/'+b+'.webp',cv2.imread(O+'../w/'+a+'.png'),[cv2.IMWRITE_WEBP_QUALITY,96])
