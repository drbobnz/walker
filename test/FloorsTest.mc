import Toybox.Test;
import Toybox.Application;

(:test) class FloorSample {
	var floorsClimbed;
	function initialize(value) { floorsClimbed = value; }
}

// Inject monitor readings, but exercise Walker's real timer and counter methods.
(:test) class FloorTestView extends WalkerView {
	var sample = 10;
	var today = 100;
	function initialize() { steps = 0; }
	function updateFloors(info, day) {
		WalkerView.updateFloors(new FloorSample(sample), today);
	}
	function readMissingMonitor() { WalkerView.updateFloors(null, today); }
	function tick(value) {
		sample = value;
		updateFloors(null, today);
	}
}

(:test) function floorTimerLifecycle(logger) {
	var view = new FloorTestView();
	view.onTimerStart();
	view.tick(13);
	Test.assertEqual(view.floors, 3);
	view.onTimerStart(); // Duplicate start must not lose the baseline.
	view.sample = 14;
	view.onTimerPause(); // Boundary reading includes the final floor.
	Test.assertEqual(view.floors, 4);
	view.tick(20);
	Test.assertEqual(view.floors, 4);
	view.onTimerStop(); // Duplicate stop must not add paused floors.
	view.onTimerResume();
	view.tick(22);
	Test.assertEqual(view.floors, 6);
	view.onTimerStop();
	view.onTimerReset();
	Test.assertEqual(view.floors, 0);
	view.onTimerStart();
	view.tick(23);
	Test.assertEqual(view.floors, 1);
	return true;
}

(:test) function floorMidnight(logger) {
	var view = new FloorTestView();
	view.onTimerStart();
	view.tick(13);
	view.today++;
	view.tick(2);
	Test.assertEqual(view.floors, 5);
	view.tick(4);
	Test.assertEqual(view.floors, 7);
	view.onTimerPause();
	view.today++;
	view.tick(12);
	view.onTimerResume();
	view.tick(13);
	Test.assertEqual(view.floors, 8);
	view.today++;
	view.tick(20); // New day's count can exceed yesterday's last sample.
	Test.assertEqual(view.floors, 28);
	view.tick(0); // Counter decrease must never yield negative activity floors.
	Test.assertEqual(view.floors, 28);
	return true;
}

(:test) function floorUnavailable(logger) {
	var view = new FloorTestView();
	view.sample = null;
	view.onTimerStart();
	view.tick(12);
	Test.assert(view.floors == null);
	Test.assertEqual(view.dayFloors, 12);
	view.onTimerReset();
	view.onTimerStart();
	view.tick(null);
	Test.assert(view.floors == null);
	Test.assert(view.dayFloors == null);
	view.tick(15); // A transient missing sample can recover from the baseline.
	Test.assertEqual(view.floors, 3);
	view.sample = null;
	view.onTimerStop();
	view.tick(18);
	Test.assert(view.floors == null);
	view.onTimerResume();
	view.tick(20);
	Test.assert(view.floors == null);
	view.onTimerReset();
	view.tick(-1);
	Test.assert(view.dayFloors == null);
	return true;
}

(:test) function floorResumeLater(logger) {
	var view = new FloorTestView();
	view.onTimerStart();
	view.tick(14);
	var app = new WalkerApp();
	app.mainView = view;
	app.onStop(null);
	Test.assertEqual(Application.Properties.getValue("af"), 4);
	var resumed = new FloorTestView();
	resumed.consolidatedFloors = Application.Properties.getValue("af");
	resumed.today++;
	resumed.sample = 30;
	resumed.onTimerResume();
	resumed.tick(32);
	Test.assertEqual(resumed.floors, 6);
	resumed.onTimerReset();
	Test.assertEqual(Application.Properties.getValue("af"), 0);
	return true;
}

// Directly exercise the real floor reader when ActivityMonitor returns nothing.
(:test) function floorMissingMonitor(logger) {
    var view = new FloorTestView();
    view.readMissingMonitor();
    Test.assert(view.dayFloors == null);
    Test.assert(view.floors == null);
    return true;
}
