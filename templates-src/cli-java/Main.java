public class Main {
    static String greet(String n) { return "Hello, " + n; }
    public static void main(String[] a) {
        System.out.println(greet("KHOEM"));
        if (!greet("A").equals("Hello, A")) throw new AssertionError();
    }
}
