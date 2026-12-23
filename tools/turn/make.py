"""Write a tiny Xcode project holding only the turning test. The game itself is installed separately."""
import sys
from pathlib import Path

out = Path(sys.argv[1])
source = Path(__file__).resolve().parent / "Turn.m"
common = "PRODUCT_NAME = Turn; PRODUCT_BUNDLE_IDENTIFIER = no.potehavn.turn; GENERATE_INFOPLIST_FILE = YES; IPHONEOS_DEPLOYMENT_TARGET = 16.0; SDKROOT = iphoneos; TARGETED_DEVICE_FAMILY = \"1,2\"; CLANG_ENABLE_MODULES = YES; CLANG_ENABLE_OBJC_ARC = YES; CODE_SIGNING_ALLOWED = NO; ONLY_ACTIVE_ARCH = YES;"
project = f"""// !$*UTF8*$!
{{ archiveVersion = 1; classes = {{}}; objectVersion = 56; objects = {{
A00000000000000000000001 = {{isa = PBXProject; buildConfigurationList = A00000000000000000000002; compatibilityVersion = "Xcode 14.0"; mainGroup = A00000000000000000000003; targets = (A00000000000000000000004); }};
A00000000000000000000002 = {{isa = XCConfigurationList; buildConfigurations = (A00000000000000000000005); defaultConfigurationName = Debug; }};
A00000000000000000000005 = {{isa = XCBuildConfiguration; name = Debug; buildSettings = {{ {common} }}; }};
A00000000000000000000003 = {{isa = PBXGroup; children = (A00000000000000000000006, A00000000000000000000007); sourceTree = "<group>"; }};
A00000000000000000000006 = {{isa = PBXFileReference; lastKnownFileType = sourcecode.c.objc; name = Turn.m; path = "{source}"; sourceTree = "<absolute>"; }};
A00000000000000000000007 = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; path = Turn.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};
A00000000000000000000008 = {{isa = PBXBuildFile; fileRef = A00000000000000000000006; }};
A00000000000000000000009 = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = (A00000000000000000000008); runOnlyForDeploymentPostprocessing = 0; }};
A00000000000000000000004 = {{isa = PBXNativeTarget; name = Turn; productName = Turn; productType = "com.apple.product-type.bundle.ui-testing"; productReference = A00000000000000000000007; buildPhases = (A00000000000000000000009); buildRules = (); dependencies = (); buildConfigurationList = A00000000000000000000002; }};
}}; rootObject = A00000000000000000000001; }}
"""
scheme = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1600" version="1.3">
<TestAction buildConfiguration="Debug" shouldUseLaunchSchemeArgsEnv="NO"><Testables><TestableReference skipped="NO">
<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="A00000000000000000000004" BuildableName="Turn.xctest" BlueprintName="Turn" ReferencedContainer="container:Turn.xcodeproj"/>
</TestableReference></Testables></TestAction>
</Scheme>
"""
root = out / "Turn.xcodeproj"
(root / "xcshareddata/xcschemes").mkdir(parents=True, exist_ok=True)
(root / "project.pbxproj").write_text(project)
(root / "xcshareddata/xcschemes/Turn.xcscheme").write_text(scheme)
