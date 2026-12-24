"""The two pictures (colour, bump) as the webp files the game reads: pictures.py <folder>"""
import cv2, sys
from place import W
for a, n, q in (('col', 'skin', 93), ('bump', 'bump', 90)): cv2.imwrite('%s/saber_%s.webp' % (sys.argv[1], n), cv2.imread(W + a + '.png'), [cv2.IMWRITE_WEBP_QUALITY, q])
