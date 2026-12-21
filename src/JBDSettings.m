#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import "JBDCommon.h"
@interface JBDSettingsController:PSListController @end
@implementation JBDSettingsController
- (NSArray*)specifiers{if(!_specifiers){NSMutableArray*a=[NSMutableArray array];PSSpecifier*(^g)(NSString*)=^id(NSString*n){return [PSSpecifier preferenceSpecifierNamed:n target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];};[a addObject:g(@"季伯桌面舞者")];for(NSArray*item in @[@[@"启用",JBDKeyEnabled],@[@"自动乱蹦",JBDKeyWander],@[@"轻点跳跃",JBDKeyTapJump]]){PSSpecifier*s=[PSSpecifier preferenceSpecifierNamed:item[0] target:self set:@selector(setPref:specifier:) get:@selector(getPref:) detail:nil cell:PSSwitchCell edit:nil];[s setProperty:item[1] forKey:@"key"];[a addObject:s];}[a addObject:g(@"舞风：0律动 1机器人 2迪斯科 3狂欢")];for(NSArray*item in @[@[@"舞风",JBDKeyStyle],@[@"尺寸",JBDKeySize],@[@"节拍 BPM",JBDKeyTempo],@[@"透明度（百分数）",JBDKeyOpacity]]){PSSpecifier*s=[PSSpecifier preferenceSpecifierNamed:item[0] target:self set:@selector(setPref:specifier:) get:@selector(getPref:) detail:nil cell:PSEditTextCell edit:nil];[s setProperty:item[1] forKey:@"key"];[a addObject:s];}_specifiers=a;}return _specifiers;}
- (id)getPref:(PSSpecifier*)s{CFPropertyListRef v=CFPreferencesCopyAppValue((__bridge CFStringRef)[s propertyForKey:@"key"],(__bridge CFStringRef)JBD_DOMAIN);return v?CFBridgingRelease(v):@0;}
- (void)setPref:(id)v specifier:(PSSpecifier*)s{JBDSetValue([s propertyForKey:@"key"],v);JBDPostPrefsChanged();}
@end
