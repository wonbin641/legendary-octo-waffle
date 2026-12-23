"""The two pictures (colour, bump) as the webp files the game reads: pictures.py <folder>"""
import cv2, sys
from place import W
for a in ('col', 'bump'): cv2.imwrite('%s/elder_%s.webp' % (sys.argv[1], {'col': 'skin', 'bump': 'bump'}[a]), cv2.imread(W + a + '.png'), [cv2.IMWRITE_WEBP_QUALITY, 94])
