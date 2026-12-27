# Test Priority: dart:ui

## Essential

Core classes used in virtually every Flutter application.

| Class | Description |
| --- | --- |
| Color | Color representation - fundamental to all styling |
| Offset | 2D point - used everywhere for positioning |
| Size | Width/height dimensions - layout fundamentals |
| Rect | Rectangle geometry - layout and rendering |
| RRect | Rounded rectangle - common UI element |
| Radius | Corner radius - rounded corners |
| Paint | Drawing style/color - all custom painting |
| Path | Vector paths - shapes and clipping |
| Canvas | Drawing surface - custom painting |
| Image | Bitmap images - displaying images |
| Paragraph | Text layout - text rendering |
| ParagraphBuilder | Text construction - building text |
| Locale | Language/region - internationalization |
| FontWeight | Text weight - typography |
| Shadow | Drop shadows - visual effects |
| Gradient | Color gradients - backgrounds and fills |
| TextStyle | Text styling - all text rendering |
| FontStyle | Whether to use the italic type variation of glyphs in the font |
| TextAlign | Whether and how to align text horizontally |
| TextDirection | The direction in which text flows |

## Important

Commonly used classes for intermediate Flutter development.

| Class | Description |
| --- | --- |
| ParagraphStyle | Paragraph formatting |
| ParagraphConstraints | Text layout constraints |
| StrutStyle | Line height control |
| TextBox | Text measurement |
| TextDecoration | Underline/strikethrough |
| TextHeightBehavior | Line height behavior |
| TextPosition | Cursor position in text |
| TextRange | Text selection range |
| ColorFilter | Color transformations |
| ImageFilter | Blur and matrix effects |
| MaskFilter | Blur effects |
| Shader | Custom shaders |
| ImageShader | Image-based shaders |
| Picture | Recorded drawing commands |
| PictureRecorder | Recording canvas operations |
| Vertices | Custom vertex drawing |
| FontFeature | OpenType font features |
| FontVariation | Variable font axes |
| LineMetrics | Text line measurements |
| GlyphInfo | Individual glyph data |
| RSTransform | Rotation/scale transform |
| Tangent | Path tangent info |
| ViewPadding | Safe area insets |
| AppLifecycleState | States that an application can be in once it is running |
| BlendMode | Algorithms to use when painting on the canvas |
| Clip | Different ways to clip content |
| FilterQuality | Quality levels for image sampling in ImageFilter and Shader objects that sample images... |
| PaintingStyle | Painting style |
| StrokeCap | Stroke cap |
| TextBaseline | A horizontal line used for aligning text |
| TileMode | Tile mode |

## Secondary

Specialized classes for advanced use cases.

| Class | Description |
| --- | --- |
| SceneBuilder | Scene graph construction |
| Scene | Rendered scene |
| PathMetrics | Path measurement |
| PathMetric | Individual path segment |
| PathMetricIterator | Path iteration |
| OffsetBase | Base class for Offset |
| RSuperellipse | Superellipse shapes |
| PlatformDispatcher | Platform events |
| FlutterView | View abstraction |
| GestureSettings | Gesture configuration |
| ViewConstraints | View size constraints |
| ViewFocusEvent | Focus events |
| Display | Display information |
| DisplayFeature | Screen cutouts/folds |
| FrameTiming | Frame performance |
| FrameInfo | Frame metadata |
| FrameData | Frame data |
| KeyData | Keyboard events |
| PointerData | Touch/mouse events |
| PointerDataPacket | Batched pointer events |
| SemanticsAction | Accessibility actions |
| SemanticsActionEvent | Accessibility events |
| SemanticsFlag | Accessibility flags |
| SemanticsUpdate | Accessibility updates |
| SemanticsUpdateBuilder | Building accessibility |
| StringAttribute | Text attributes |
| SpellOutStringAttribute | Spell-out attribute |
| LocaleStringAttribute | Locale attribute |
| Codec | Image codec |
| ImageDescriptor | Image metadata |
| ImmutableBuffer | Immutable byte buffer |
| TargetImageSize | Image sizing |
| AccessibilityFeatures | Accessibility settings |
| SystemColor | System color access |
| Brightness | Brightness |
| AppExitResponse | The possible responses to a request to exit the application |
| BlurStyle | Blur style |
| BoxHeightStyle | Defines various ways to vertically bound the boxes returned by Paragraph.getBoxesForRange |
| BoxWidthStyle | Defines various ways to horizontally bound the boxes returned by... |
| ClipOp | Defines how a new clip region should be merged with the existing clip region |
| ColorSpace | The color space describes the colors that are available to an Image |
| Hyphens | The behavior of soft hyphens (U+00AD) at a line break |
| ImageByteFormat | Image byte format |
| PathFillType | Determines the winding rule that decides how the interior of a Path is calculated |
| PathOperation | Path operation |
| PlaceholderAlignment | Where to vertically align the placeholder relative to the surrounding text |
| PointMode | Point mode |
| PointerDeviceKind | The kind of pointer device |
| StrokeJoin | Stroke join |
| TextAffinity | A way to disambiguate a TextPosition when its offset could match two different... |
| TextDecorationStyle | The style in which to draw a text decoration |
| TextLeadingDistribution | Text leading distribution |
| VertexMode | Vertex mode |

## Hardly Relevant

Internal/low-level classes rarely used directly.

| Class | Description |
| --- | --- |
| EngineLayer | Base engine layer |
| BackdropFilterEngineLayer | Backdrop filter layer |
| ClipPathEngineLayer | Clip path layer |
| ClipRectEngineLayer | Clip rect layer |
| ClipRRectEngineLayer | Clip rounded rect layer |
| ClipRSuperellipseEngineLayer | Clip superellipse layer |
| ColorFilterEngineLayer | Color filter layer |
| ImageFilterEngineLayer | Image filter layer |
| OffsetEngineLayer | Offset layer |
| OpacityEngineLayer | Opacity layer |
| ShaderMaskEngineLayer | Shader mask layer |
| TransformEngineLayer | Transform layer |
| CallbackHandle | Callback registration |
| ChannelBuffers | Platform channel buffers |
| DartPluginRegistrant | Plugin registration |
| FragmentProgram | Fragment shader program |
| FragmentShader | Fragment shader instance |
| UniformFloatSlot | Shader uniform slot |
| UniformVec2Slot | Shader vec2 slot |
| UniformVec3Slot | Shader vec3 slot |
| UniformVec4Slot | Shader vec4 slot |
| ImageSamplerSlot | Shader image sampler |
| IsolateNameServer | Isolate communication |
| PluginUtilities | Plugin utilities |
| RootIsolateToken | Root isolate token |
| PictureRasterizationException | Picture error |
| SystemColorPalette | System color palette |
| AppExitType | The type of application exit to perform when calling ServicesBinding.exitApplication |
| CheckedState | Checked state of a semantics node |
| DartPerformanceMode | Various performance modes for tuning the Dart VM's GC performance |
| DisplayCornerRadii | A set of radii for the four corners of the display |
| DisplayFeatureState | State of the display feature, which contains information about the posture for... |
| DisplayFeatureType | Type of DisplayFeature, describing the DisplayFeature behaviour and if it obstructs... |
| FramePhase | Various important time points in the lifetime of a frame |
| HitTestRequest | A request to evaluate the content of a view at a specific position |
| HitTestResponse | The results of hit testing a view at a specific position |
| KeyEventDeviceType | Key event device type |
| KeyEventType | Key event type |
| PixelFormat | The format of pixel data given to decodeImageFromPixels |
| PointerChange | How the pointer has changed since the last report |
| PointerSignalKind | The kind of pointer signal event |
| SemanticsHitTestBehavior | Describes how a semantic node should behave during hit testing |
| SemanticsInputType | Describe the type of data for an input field |
| SemanticsRole | An enum to describe the role for a semantics node |
| SemanticsValidationResult | The validation result of a form field |
| TargetPixelFormat | The format of pixel data of the texture generated by decodeImageFromPixels |
| Tristate | Tristate flags for a semantics not |
| UniformArray | An array of bindings to uniforms of the same type T |
| UniformMat2Slot | A binding to a uniform of type mat2 |
| UniformMat3Slot | A binding to a uniform of type mat3 |
| UniformMat4Slot | A binding to a uniform of type mat4 |
| UniformType | A binding into a uniform defined in a shader |
| ViewFocusDirection | Represents the direction in which the focus transitioned across FlutterViews |
| ViewFocusState | Represents the focus state of a given FlutterView |
