//
//  MetalCompilerWarnings
//
//  Created by Chad Etzel on 2/26/26.
//

#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

NS_ASSUME_NONNULL_BEGIN

/// Result object that contains both the compiled library and any compilation messages
@interface MetalShaderCompilationResult : NSObject

/// The compiled Metal library, or nil if compilation failed
@property (nonatomic, strong, nullable) id<MTLLibrary> library;

/// Error if compilation failed completely
@property (nonatomic, strong, nullable) NSError *error;

@end

/// Helper class to compile Metal shaders and capture both errors and warnings
@interface MetalShaderCompiler : NSObject

/// Compiles Metal shader source code and returns both the library and any warnings
/// @param source The Metal shader source code
/// @param device The Metal device to compile for
/// @param options Compile options (can be nil)
/// @return A result object containing the library, error, and/or warning
+ (MetalShaderCompilationResult *)compileShaderSource:(NSString *)source
                                               device:(id<MTLDevice>)device
                                              options:(nullable MTLCompileOptions *)options;

@end

NS_ASSUME_NONNULL_END
