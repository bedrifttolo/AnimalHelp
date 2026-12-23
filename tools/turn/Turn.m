// Holds the simulator every way a player can and takes a picture each time. tools/turn/look.py judges the pictures.
// It never asks the game itself anything: drawing on the processor makes each such question take half a minute.
@import XCTest;

@interface Turn : XCTestCase
@end

@implementation Turn

- (void)testSideways {
	NSString *out = NSProcessInfo.processInfo.environment[@"OUT"];
	NSArray *ways = @[ @[ @"upright", @(UIDeviceOrientationPortrait) ], @[ @"left", @(UIDeviceOrientationLandscapeLeft) ],
		@[ @"right", @(UIDeviceOrientationLandscapeRight) ], @[ @"upright-again", @(UIDeviceOrientationPortrait) ] ];
	for (NSArray *way in ways) {
		XCUIDevice.sharedDevice.orientation = [way[1] integerValue];
		sleep(5);
		XCUIScreenshot *shot = XCUIScreen.mainScreen.screenshot;
		NSString *file = [NSString stringWithFormat:@"%@-%@.png", out, way[0]];
		BOOL saved = [shot.PNGRepresentation writeToFile:file atomically:YES];
		XCTAssertTrue(saved);
		NSLog(@"TURN %@ size=%@ turned=%ld", way[0], NSStringFromCGSize(shot.image.size), (long)shot.image.imageOrientation);
	}
}

@end
