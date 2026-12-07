// ghissues90 (GitHub #33) - an awaited call with an await in its arguments.
//
// Every case function records the calls it makes in `events` and answers them
// joined; each callee suspends once before it records its call, so a skipped
// call shows as a missing event. tom_d4rt's
// `test/ghissues90_nested_await_outer_call_test.dart` imports this file for
// native Dart's answers and runs it from source; tom_ast_generator's
// `tool/write_ghissues90_fixtures.dart` bundles it for tom_d4rt_ast's
// `test/runtime/ghissues90_nested_await_outer_call_test.dart`.
//
// ignore_for_file: await_only_futures

Future<String> confirm(List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('confirm');
  return 'receipt';
}

Future<String> second(List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('second');
  return 'two';
}

Future<void> apply(String receipt, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('apply/$receipt');
}

Future<void> apply2(String a, String b, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('apply2/$a/$b');
}

Future<String> stamp(String receipt, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('stamp/$receipt');
  return 'stamped/$receipt';
}

Future<bool> check(String receipt, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('check/$receipt');
  return receipt == 'receipt';
}

Future<int> count(List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('count');
  return 2;
}

Future<bool> lessThan(int i, int n, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('lt/$i/$n');
  return i < n;
}

bool below(int i, int n, List<String> events) {
  events.add('below/$i/$n');
  return i < n;
}

Future<String> c(List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('c');
  return 'c';
}

Future<String> b(String x, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('b/$x');
  return 'b($x)';
}

Future<String> a(String x, List<String> events) async {
  await Future<void>.delayed(Duration.zero);
  events.add('a/$x');
  return 'a($x)';
}

class Ledger {
  final List<String> events;
  Ledger(this.events);
  Future<void> post(String receipt) async {
    await Future<void>.delayed(Duration.zero);
    events.add('post/$receipt');
  }
}

class Receipt {
  final String text;
  Receipt(this.text);
}

class Poster {
  final List<String> events;
  Poster(this.events);
  Future<void> call(String receipt) async {
    await Future<void>.delayed(Duration.zero);
    events.add('poster/$receipt');
  }
}

Future<String> interpretedConstructor() async {
  final events = <String>[];
  final r = await Receipt(await confirm(events));
  events.add('receipt/${r.text}');
  events.add('after');
  return events.join(',');
}

Future<String> callableObject() async {
  final events = <String>[];
  final poster = Poster(events);
  await poster(await confirm(events));
  events.add('after');
  return events.join(',');
}

Future<String> inAssignment() async {
  final events = <String>[];
  var r = '';
  r = await stamp(await confirm(events), events);
  events.add(r);
  return events.join(',');
}

Future<String> arrowHelper(List<String> events) async =>
    await stamp(await confirm(events), events);

Future<String> inArrowBody() async {
  final events = <String>[];
  final r = await arrowHelper(events);
  events.add(r);
  return events.join(',');
}

Future<String> direct() async {
  final events = <String>[];
  await apply(await confirm(events), events);
  events.add('after');
  return events.join(',');
}

Future<String> directThenReturn() async {
  final events = <String>[];
  await apply(await confirm(events), events);
  return events.join(',');
}

Future<String> split() async {
  final events = <String>[];
  final receipt = await confirm(events);
  await apply(receipt, events);
  events.add('after');
  return events.join(',');
}

Future<String> noOuterAwait() async {
  final events = <String>[];
  apply(await confirm(events), events);
  events.add('after');
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return events.join(',');
}

Future<String> methodCall() async {
  final events = <String>[];
  final ledger = Ledger(events);
  await ledger.post(await confirm(events));
  events.add('after');
  return events.join(',');
}

Future<String> constructorCall() async {
  final events = <String>[];
  final v = await Future<String>.value(await confirm(events));
  events.add('value/$v');
  events.add('after');
  return events.join(',');
}

Future<String> functionExpression() async {
  final events = <String>[];
  await ((String r) async {
    await Future<void>.delayed(Duration.zero);
    events.add('fx/$r');
  })(await confirm(events));
  events.add('after');
  return events.join(',');
}

Future<String> functionVariable() async {
  final events = <String>[];
  final f = apply;
  await f(await confirm(events), events);
  events.add('after');
  return events.join(',');
}

Future<String> twoInner() async {
  final events = <String>[];
  await apply2(await confirm(events), await second(events), events);
  events.add('after');
  return events.join(',');
}

Future<String> depthThree() async {
  final events = <String>[];
  final r = await a(await b(await c(events), events), events);
  events.add(r);
  return events.join(',');
}

Future<String> depthThreeStatement() async {
  final events = <String>[];
  await a(await b(await c(events), events), events);
  events.add('after');
  return events.join(',');
}

Future<String> inReturnHelper(List<String> events) async {
  return await stamp(await confirm(events), events);
}

Future<String> inReturn() async {
  final events = <String>[];
  final r = await inReturnHelper(events);
  events.add(r);
  return events.join(',');
}

Future<String> inInitializer() async {
  final events = <String>[];
  final r = await stamp(await confirm(events), events);
  events.add(r);
  return events.join(',');
}

Future<String> inIf() async {
  final events = <String>[];
  if (await check(await confirm(events), events)) {
    events.add('then');
  } else {
    events.add('else');
  }
  events.add('after');
  return events.join(',');
}

Future<String> inFor() async {
  final events = <String>[];
  for (var i = 0; await lessThan(i, await count(events), events); i++) {
    events.add('body/$i');
  }
  events.add('after');
  return events.join(',');
}

Future<String> inForSyncCall() async {
  final events = <String>[];
  for (var i = 0; below(i, await count(events), events); i++) {
    events.add('body/$i');
  }
  events.add('after');
  return events.join(',');
}

Future<String> inWhileSyncCall() async {
  final events = <String>[];
  var i = 0;
  while (below(i, await count(events), events)) {
    events.add('body/$i');
    i++;
  }
  events.add('after');
  return events.join(',');
}

Future<String> inDoWhile() async {
  final events = <String>[];
  var i = 0;
  do {
    events.add('body/$i');
    i++;
  } while (await lessThan(i, await count(events), events));
  events.add('after');
  return events.join(',');
}

Future<String> inWhile() async {
  final events = <String>[];
  var i = 0;
  while (await lessThan(i, await count(events), events)) {
    events.add('body/$i');
    i++;
  }
  events.add('after');
  return events.join(',');
}

/// The case functions by name, in the order the tests run them.
final Map<String, Future<String> Function()> cases = {
  'direct': direct,
  'directThenReturn': directThenReturn,
  'split': split,
  'noOuterAwait': noOuterAwait,
  'methodCall': methodCall,
  'constructorCall': constructorCall,
  'functionExpression': functionExpression,
  'functionVariable': functionVariable,
  'interpretedConstructor': interpretedConstructor,
  'callableObject': callableObject,
  'twoInner': twoInner,
  'depthThree': depthThree,
  'depthThreeStatement': depthThreeStatement,
  'inReturn': inReturn,
  'inInitializer': inInitializer,
  'inAssignment': inAssignment,
  'inArrowBody': inArrowBody,
  'inIf': inIf,
  'inFor': inFor,
  'inWhile': inWhile,
  'inDoWhile': inDoWhile,
  'inForSyncCall': inForSyncCall,
  'inWhileSyncCall': inWhileSyncCall,
};
