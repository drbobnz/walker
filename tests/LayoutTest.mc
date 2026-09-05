import Toybox.Graphics;
import Toybox.Test;

(:test) class LayoutTestView extends WalkerView {
	function getBackgroundColor() { return Graphics.COLOR_WHITE; }
}

// Use the simulator's actual font metrics while checking bottom-row draw calls.
(:test) class LayoutTestDc {
	var dc;
	var size;
	var colour;
	var dailyValues = 0;
	var layout;
	var floorIconX;
	function initialize(realDc, width) {
		dc = realDc;
		size = width;
		layout = getLayout();
	}
	function getWidth() { return size; }
	function getHeight() { return size; }
	function getTextDimensions(text, font) { return dc.getTextDimensions(text, font); }
	function setColor(foreground, background) { colour = foreground; }
	function fillRectangle(x, y, w, h) {}
	function fillRoundedRectangle(x, y, w, h, r) {}
	function fillCircle(x, y, r) {}
	function fillPolygon(points) {}
	function drawLine(x, y, x2, y2) {}
	function drawBitmap(x, y, bitmap) {
		if (x > size / 2) { floorIconX = x; }
		Test.assert(y >= layout[2]);
		Test.assert(y + bitmap.getHeight() <= layout[3]);
		// All four corners must fit inside the circular display.
		var r = size / 2;
		for (var i = 0; i < 2; i++) {
			var px = x + i * bitmap.getWidth();
			for (var j = 0; j < 2; j++) {
				var py = y + j * bitmap.getHeight();
				Test.assert((px-r)*(px-r) + (py-r)*(py-r) <= r*r);
			}
		}
	}
	function drawText(x, y, font, text, justify) {
		if (y != layout[19] && y != layout[20]) { return; }
		var dims = dc.getTextDimensions(text, font);
		Test.assert(y - dims[1] / 2 >= layout[2]);
		Test.assert(y + dims[1] / 2 <= layout[3]);
		if (x > size / 2) {
			Test.assert(x + dims[0] < floorIconX);
		} else {
			Test.assert(x - dims[0] > layout[21] + 28);
		}
		if (y == layout[20]) {
			Test.assertEqual(colour, Graphics.COLOR_RED);
			dailyValues++;
		}
	}
}

(:test) function floorLayoutsBothBackgrounds(logger) {
	var width = getLayout()[3] == 340 ? 390 : 454;
	var bitmap = Graphics.createBufferedBitmap({:width => width, :height => width});
	var dc = new LayoutTestDc(bitmap.get().getDc(), width);
	var view = new LayoutTestView();
	view.steps = 88888;
	view.daySteps = 88888;
	view.floors = 888;
	view.dayFloors = 888;
	view.onUpdate(dc);
	view.darkModeFromSetting = true;
	view.onUpdate(dc);
	view.floors = null;
	view.dayFloors = null;
	view.onUpdate(dc);
	Test.assertEqual(dc.dailyValues, 6);
	logger.debug("Verified " + width + "px: both backgrounds, red daily totals, 888 floors and unavailable placeholders.");
	return true;
}
