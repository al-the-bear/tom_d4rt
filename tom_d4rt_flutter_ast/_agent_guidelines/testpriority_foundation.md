# Test Priority: foundation

The hand-maintained tiers of the bridged classes, the input of `tool/testplan_report.dart`. Every row names a class the bridges register (the guard `test/testplan_fresh_test.dart` checks it); a bridged class no priority file names is Hardly Relevant. The counts and coverage are measured in the generated `testplan_*.md` files.

## Essential

Core classes used in virtually every Flutter application.

| Class | Description |
| --- | --- |
| Key | Widget identity - fundamental to Flutter |
| LocalKey | Local widget identity |
| ValueKey | Value-based key |
| UniqueKey | Unique widget key |

## Important

Commonly used classes for intermediate Flutter development.

| Class | Description |
| --- | --- |
| FlutterError | Error handling |
| FlutterErrorDetails | Error details |
| ErrorDescription | Error description |
| ErrorHint | Error hints |
| ErrorSummary | Error summary |
| DiagnosticsNode | Debug diagnostics |
| DiagnosticPropertiesBuilder | Building diagnostics |
| BindingBase | Binding base class |
| LicenseEntry | License information |
| LicenseEntryWithLineBreaks | License with formatting |
| LicenseRegistry | License registry |
| LicenseParagraph | License paragraph |
| Diagnosticable | A mixin class for providing string and DiagnosticsNode debug representations... |
| TargetPlatform | The platform the application is running on |

## Secondary

Specialized classes for advanced use cases.

| Class | Description |
| --- | --- |
| ObserverList | Observer pattern |
| HashedObserverList | Hashed observer list |
| StackFrame | Stack frame info |
| StackFilter | Stack filtering |
| RepetitiveStackFrameFilter | Repetitive frame filter |
| PartialStackFrame | Partial frame info |
| ReadBuffer | Binary reading |
| WriteBuffer | Binary writing |
| SynchronousFuture | Sync future wrapper |
| FlutterTimeline | Timeline events |
| TimedBlock | Timed code block |
| AggregatedTimedBlock | Aggregated timing |
| AggregatedTimings | Timing aggregation |
| PersistentHashMap | Immutable hash map |
| Unicode | Unicode utilities |
| BitField | Bit manipulation |
| DiagnosticLevel | The various priority levels used to filter which diagnostics are shown and omitted |
| DiagnosticableTree | A base class for providing string and DiagnosticsNode debug representations describing... |
| DiagnosticableTreeMixin | A mixin that helps dump string and DiagnosticsNode representations of trees |
| DiagnosticsProperty | Property with a value of type T |
| DoubleProperty | Property describing a double value with an optional unit of measurement |
| EnumProperty | DiagnosticsProperty that has an Enum as value |
| Factory | A factory interface that also reports the type of the created objects |
| FlagProperty | Property where the description is either ifTrue or ifFalse depending on whether value... |
| IntProperty | An int valued property with an optional unit the value is measured in |
| IterableProperty | Property with an `Iterable<T>` value that can be displayed with different... |
| StringProperty | Property which encloses its string value in quotes |

## Hardly Relevant

Internal/low-level classes rarely used directly.

| Class | Description |
| --- | --- |
| Category | Internal category |
| DiagnosticsStackTrace | Stack diagnostics |
| DocumentationIcon | Doc icon annotation |
| ErrorSpacer | Error formatting |
| FlutterMemoryAllocations | Memory tracking |
| ObjectCreated | Object lifecycle |
| ObjectDisposed | Object lifecycle |
| ObjectEvent | Object events |
| Summary | Summary annotation |
| CachingIterable | A lazy caching version of Iterable |
| DiagnosticableNode | DiagnosticsNode that lazily calls the associated Diagnosticable value to implement... |
| DiagnosticableTreeNode | DiagnosticsNode for an instance of DiagnosticableTree |
| DiagnosticsBlock | DiagnosticsNode that exists mainly to provide a container for other diagnostics that... |
| DiagnosticsSerializationDelegate | A delegate that configures how a hierarchy of DiagnosticsNodes should be serialized |
| DiagnosticsTreeStyle | Styles for displaying a node in a DiagnosticsNode tree |
| FlagsSummary | A summary of multiple properties, indicating whether each of them is present... |
| FoundationServiceExtensions | Service extension constants for the foundation library |
| MemoryAllocations | Memory allocations |
| MessageProperty | Debugging message displayed like a property |
| ObjectFlagProperty | A property where the important diagnostic information is primarily whether the value... |
| PercentProperty | Property which clamps a double to between 0 and 1 and formats it as a percentage |
| TextTreeConfiguration | Configuration specifying how a particular DiagnosticsTreeStyle should be rendered as... |
| TextTreeRenderer | Renderer that creates ASCII art representations of trees of DiagnosticsNode objects |
