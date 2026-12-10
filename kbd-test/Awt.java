import java.awt.*;
import java.awt.event.*;

public class Awt {
    public static void main(String[] a) {
        Frame f = new Frame("kbdtest");
        f.setSize(300, 300);
        f.setFocusTraversalKeysEnabled(false);
        f.addKeyListener(new KeyAdapter() {
            void p(String s, KeyEvent e) { System.out.println(s + " vk=" + e.getKeyCode()); System.out.flush(); }
            public void keyPressed(KeyEvent e) { p("DOWN", e); }
            public void keyReleased(KeyEvent e) { p("UP", e); }
        });
        f.setVisible(true);
        f.requestFocus();
    }
}
