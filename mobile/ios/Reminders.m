// Friendly notes while the player is away. The game writes Documents/reminder.json whenever the plan changes; this file
// watches the folder and hands the plan to iOS, which shows the app icon with each note. No server, no tracking.
@import Foundation;
@import UserNotifications;

@interface PawReminders : NSObject
@end

@implementation PawReminders
static dispatch_source_t watch;
static dispatch_queue_t line;
static NSString *last;

+ (void)load {
	NSString *folder = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	int fd = open(folder.fileSystemRepresentation, O_EVTONLY);
	if (fd < 0) return;
	// One at a time, in order: leaving and coming back can follow close upon each other.
	line = dispatch_queue_create("no.potehavn.harbor.notes", dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_UTILITY, 0));
	watch = dispatch_source_create(DISPATCH_SOURCE_TYPE_VNODE, fd, DISPATCH_VNODE_WRITE, line);
	dispatch_source_set_event_handler(watch, ^{ [self read:folder]; });
	dispatch_resume(watch);
}

+ (void)read:(NSString *)folder {
	NSString *text = [NSString stringWithContentsOfFile:[folder stringByAppendingPathComponent:@"reminder.json"] encoding:NSUTF8StringEncoding error:nil];
	if (!text.length || [text isEqualToString:last]) return;
	NSDictionary *plan = [NSJSONSerialization JSONObjectWithData:[text dataUsingEncoding:NSUTF8StringEncoding] options:0 error:nil];
	if (![plan isKindOfClass:NSDictionary.class]) return;
	last = text;
	UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
	[center removeAllPendingNotificationRequests];
	[center removeAllDeliveredNotifications];
	if (![plan[@"on"] boolValue]) return;
	NSArray *notes = [plan[@"notes"] isKindOfClass:NSArray.class] ? plan[@"notes"] : @[];
	// iOS asks the player once. Without a yes, nothing is planned.
	[center requestAuthorizationWithOptions:UNAuthorizationOptionAlert | UNAuthorizationOptionSound completionHandler:^(BOOL yes, NSError *error) { dispatch_async(line, ^{
		// The settings in the game tell the player when the phone says no.
		[yes ? @"yes" : @"no" writeToFile:[folder stringByAppendingPathComponent:@"reminder.ok"] atomically:YES encoding:NSUTF8StringEncoding error:nil];
		// The question can stay open for a while. Only the newest plan counts.
		if (!yes || ![text isEqualToString:last]) return;
		[notes enumerateObjectsUsingBlock:^(NSDictionary *n, NSUInteger i, BOOL *stop) {
			NSTimeInterval wait = [n[@"at"] doubleValue] - NSDate.date.timeIntervalSince1970;
			if (wait < 1) return;
			UNMutableNotificationContent *note = [UNMutableNotificationContent new];
			note.title = [n[@"title"] description];
			note.body = [n[@"text"] description];
			note.sound = UNNotificationSound.defaultSound;
			note.threadIdentifier = @"paw";
			UNTimeIntervalNotificationTrigger *when = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:wait repeats:NO];
			[center addNotificationRequest:[UNNotificationRequest requestWithIdentifier:[NSString stringWithFormat:@"paw%lu", (unsigned long)i] content:note trigger:when] withCompletionHandler:nil];
		}];
	}); }];
}
@end
