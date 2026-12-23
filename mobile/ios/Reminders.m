// One friendly local notification at a time. The game writes Documents/reminder.json whenever the
// plan changes; this file watches the folder and hands the plan to iOS. No server, no tracking.
@import Foundation;
@import UserNotifications;

@interface PawReminders : NSObject
@end

@implementation PawReminders
static dispatch_source_t watch;
static NSString *last;

+ (void)load {
	NSString *folder = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	int fd = open(folder.fileSystemRepresentation, O_EVTONLY);
	if (fd < 0) return;
	watch = dispatch_source_create(DISPATCH_SOURCE_TYPE_VNODE, fd, DISPATCH_VNODE_WRITE, dispatch_get_global_queue(QOS_CLASS_UTILITY, 0));
	NSString *file = [folder stringByAppendingPathComponent:@"reminder.json"];
	dispatch_source_set_event_handler(watch, ^{ [self read:file]; });
	dispatch_resume(watch);
}

+ (void)read:(NSString *)file {
	NSString *text = [NSString stringWithContentsOfFile:file encoding:NSUTF8StringEncoding error:nil];
	if (!text.length || [text isEqualToString:last]) return;
	NSDictionary *plan = [NSJSONSerialization JSONObjectWithData:[text dataUsingEncoding:NSUTF8StringEncoding] options:0 error:nil];
	if (![plan isKindOfClass:NSDictionary.class]) return;
	last = text;
	UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
	[center removePendingNotificationRequestsWithIdentifiers:@[ @"paw" ]];
	if (![plan[@"on"] boolValue]) return;
	NSTimeInterval wait = [plan[@"at"] doubleValue] - NSDate.date.timeIntervalSince1970;
	// iOS asks the player once. Without a yes, nothing is planned.
	[center requestAuthorizationWithOptions:UNAuthorizationOptionAlert completionHandler:^(BOOL yes, NSError *error) {
		if (!yes || wait < 60) return;
		UNMutableNotificationContent *note = [UNMutableNotificationContent new];
		note.title = [plan[@"title"] description];
		note.body = [plan[@"text"] description];
		UNTimeIntervalNotificationTrigger *when = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:wait repeats:NO];
		[center addNotificationRequest:[UNNotificationRequest requestWithIdentifier:@"paw" content:note trigger:when] withCompletionHandler:nil];
	}];
}
@end
