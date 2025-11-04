//  ViewController.h

#import <Cocoa/Cocoa.h>
#import "GraphView.h"


@interface ViewController : NSViewController

@property (weak) IBOutlet NSTextField *litersInputTextField;

@property (weak) IBOutlet NSTextField *alertMessageLabel;

@property (weak) IBOutlet NSTextField *recommendationLabel;

@property (weak) IBOutlet NSBox *weeklyGraphBox;

@property (weak) IBOutlet NSBox *monthlyGraphBox;

- (IBAction)registerConsumptionAction:(id)sender;

-(IBAction)clearDataAction:(id)sender;

@end
