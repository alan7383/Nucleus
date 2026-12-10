// Throwaway: prints what `map_event` gives for each real key event.
#[allow(dead_code)]
#[path = "../src/keymap.rs"]
mod keymap;
use tao::{
    event::{ElementState, Event, WindowEvent},
    event_loop::{ControlFlow, EventLoop},
    window::WindowBuilder,
};

#[cfg(target_os = "macos")]
extern "C" {
    fn inject_start();
}

fn main() {
    let event_loop = EventLoop::new();
    let window = WindowBuilder::new().with_title("kbdtest").build(&event_loop).unwrap();
    let mut held = keymap::HeldKeys::default();
    #[cfg(target_os = "macos")]
    unsafe { inject_start() };
    event_loop.run(move |event, _, flow| {
        let _keep = &window;
        *flow = ControlFlow::Wait;
        if let Event::WindowEvent { event: WindowEvent::KeyboardInput { event: ke, is_synthetic: false, .. }, .. } = event {
            let un = ke.key_without_modifiers();
            let mapped = keymap::map_event(ke.physical_key, &ke.logical_key, &un, keymap::HOST_KEYPAD_NAV_CODES);
            let (vk, _) = if ke.state == ElementState::Pressed { held.press(ke.physical_key, ke.repeat, mapped) } else { held.release(ke.physical_key, mapped) };
            let s = if ke.state == ElementState::Pressed { "DOWN" } else { "UP" };
            println!("{s} vk={vk} physical={:?} unmodified={un:?} logical={:?}", ke.physical_key, ke.logical_key);
        }
    });
}
