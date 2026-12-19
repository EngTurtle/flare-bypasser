import os

import cv2

from flare_bypasser.flare_bypasser import Solver


def test_finds_turnstile_checkbox_on_chrome_159_screenshot():
  # 1337x challenge page rendered by Chrome 159: a heading glyph has an area close to the
  # checkbox's, which used to make the detector discard the checkbox.
  image = cv2.imread(os.path.join(os.path.dirname(__file__), 'turnstile_chrome159.jpg'))
  click = Solver.get_flare_click_point(image)
  assert click is not None
  x, y = click
  assert 35 <= x <= 56 and 327 <= y <= 348  # checkbox bounding rect (35, 327, 21, 21)
