abstract class Contract { set amount(int value); }
class Plain implements Contract {}
Object main() => Plain();
