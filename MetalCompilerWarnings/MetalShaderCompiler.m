//
//  MetalCompilerWarnings
//
//  Created by Chad Etzel on 2/26/26.
//

#import "MetalShaderCompiler.h"

@implementation MetalShaderCompilationResult
@end

@implementation MetalShaderCompiler

+ (MetalShaderCompilationResult *)compileShaderSource:(NSString *)source
                                               device:(id<MTLDevice>)device
                                              options:(MTLCompileOptions *)options {
    MetalShaderCompilationResult *result = [[MetalShaderCompilationResult alloc] init];
    
    NSError *error = nil;
    
    // Call the Objective-C method directly to get both library AND error
    // according to docs, in Objective-C, newLibraryWithSource:options:error: can return
    // a valid library AND populate the error pointer with warnings (error code 4)
    // https://developer.apple.com/documentation/metal/mtldevice/makelibrary(source:options:)?language=objc
    id<MTLLibrary> library = [device newLibraryWithSource:source
                                                  options:options
                                                    error:&error];
    
    result.library = library;
    result.error = error;
    
    return result;
}

@end
