//
//  ContentView.swift
//  MetalCompilerWarnings
//
//  Created by Chad Etzel on 2/26/26.
//

import SwiftUI
import Metal
import MetalKit

// no errors nor warnings
fileprivate let cleanFragmentShader = """
    #include <metal_stdlib>
    using namespace metal;
    
    struct VertexOut {
        float4 position [[position]];
        float2 texCoord;
    };
    
    fragment float4 fragmentShader(VertexOut in [[stage_in]]) {
        return float4(1.0, 0.0, 0.0, 1.0); // green
    }
    """

// missing semi-colons
fileprivate let errorsOnlyFragmentShader = """
    #include <metal_stdlib>
    using namespace metal;
    
    struct VertexOut {
        float4 position [[position]];
        float2 texCoord
    };
    
    fragment float4 fragmentShader(VertexOut in [[stage_in]]) {
        return float4(1.0, 0.0, 0.0, 1.0)
    }
    """

// warnings: unused variables, error: no return value from fragementShader function
fileprivate let errorsAndWarningsFragmentShader = """
    #include <metal_stdlib>
    using namespace metal;
    
    struct VertexOut {
        float4 position [[position]];
        float2 texCoord;
    };
    
    fragment float4 fragmentShader(VertexOut in [[stage_in]]) {
        float f = 42.0;
        float g = 9.41;
    }
    """

// warnings: unused variable
fileprivate let warningsOnlyFragmentShader = """
    #include <metal_stdlib>
    using namespace metal;
    
    struct VertexOut {
        float4 position [[position]];
        float2 texCoord;
    };
    
    fragment float4 fragmentShader(VertexOut in [[stage_in]]) {
        float f = 42.0;
        return float4(1.0, 0.0, 0.0, 1.0); // green
    }
    """

struct CompilerView: View {
    let title: String
    let source: String
    @State private var errors: String = "awaiting compile"
    @State private var lib: MTLLibrary? = nil

    var body: some View {
        VStack(spacing: 20) {
            Text(title)
                .font(.title)
            Text(source)
                .font(.system(size: 10))
                .monospaced()
                .foregroundStyle(.white)
                .background(.black.mix(with: .white, by: 0.2))
            Button("Compile Swift Sync") {
                let result = compileSwiftSync(source)
                self.lib = result.library
                self.errors = result.error?.localizedDescription ?? "no errors/warnings"
            }
            Button("Compile Swift Async") {
                Task {
                    let result = await compileSwiftAsync(source)
                    self.lib = result.library
                    self.errors = result.error?.localizedDescription ?? "no errors/warnings"
                }
            }
            Button("Compile Swift Callback") {
                Task {
                    compileSwiftCallback(source) { lib, err in
                        self.lib = lib
                        self.errors = err?.localizedDescription ?? "no errors/warnings"
                    }

                }
            }
            Button("Compile Obj-C Bridged") {
                let result = compileObjcBridge(source)
                self.lib = result.library
                self.errors = result.error?.localizedDescription ?? "no errors/warnings"
            }
            Divider()
            Text("Library")
                .font(.title3)
                .bold()
            Text(lib != nil ? lib.debugDescription : "no library")

            Divider()
            Text("Errors/Warnings")
                .font(.title3)
                .bold()
            Text(errors)
        }
    }

    // Swift Sync
    func compileSwiftSync(_ source: String) -> (library: MTLLibrary?, error: Error?) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("device is nil. Please run on device which has a GPU device")
        }
        do {
            let lib = try device.makeLibrary(source: source, options: nil)
            return (library: lib, error: nil)
        } catch {
            return (library: nil, error: error)
        }
    }

    // Swift Async
    func compileSwiftAsync(_ source: String) async -> (library: MTLLibrary?, error: Error?) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("device is nil. Please run on device which has a GPU device")
        }
        do {
            let lib = try await device.makeLibrary(source: source, options: nil)
            return (library: lib, error: nil)
        } catch {
            return (library: nil, error: error)
        }
    }

    // Swift Callback
    func compileSwiftCallback(_ source: String, completion: @escaping (MTLLibrary?, Error?) -> Void) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("device is nil. Please run on device which has a GPU device")
        }
        device.makeLibrary(source: source, options: nil) { lib, err in
            completion(lib, err)
        }
    }

    // Bridged Objective-C
    func compileObjcBridge(_ source: String) -> (library: MTLLibrary?, error: Error?) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("device is nil. Please run on device which has a GPU device")
        }
        // call to Obj-C method
        let result = MetalShaderCompiler.compileShaderSource(source, device: device, options: nil)
        return (library: result.library, error: result.error)
    }
}

struct ContentView: View {

    var body: some View {
        HStack(spacing: 20) {
            // clean program, no errors or warnings
            CompilerView(title: "Clean Compile", source: cleanFragmentShader)

            Divider()

            // errors only
            CompilerView(title: "Errors Only", source: errorsOnlyFragmentShader)

            Divider()


            // errors plus warnings
            CompilerView(title: "Errors & Warnings", source: errorsAndWarningsFragmentShader)

            Divider()


            // warnings only
            CompilerView(title: "Warnings Only", source: warningsOnlyFragmentShader)
        }
        .padding()
    }


}

#Preview {
    ContentView()
}
