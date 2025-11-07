# First app in Dart/Flutter

Case assignment
Create a digital clock, just like an alarm clock, which, in landscape:

- shows the current time and possibly an alarm icon (when an alarm has been set)
- changes the brightness of the screen when the user swipes (or drags) with his/her finger with
  an horizontal motion.
  in portrait:
- shows a list of already set alarms, which can be en- and disabled
- lets the user set a color for the alarm clock
- lets the user choose between 12 and 24 hour clock notation

Some of the extra requirements are that:

- the clock should be always on (when in landscape mode)
- alarms should work
- there could be an auto brightness feature that dims the screen when used in low light
  scenarios

# Development:

- I've made this on NixOS, had issues with gstreamer and some other dependencies, had to create a flake.nix for this project to make it run, i didn't try it on mobile or other platforms such as windows or mac. It does run flawlessly on Linux though. There's still some debugging artefacts such as brightness value which could be removed but i'm racing with time to get this on git so i can send it over
  -i've used gemini and qwen to help me code this
  -i don't have any previous experience with either dart or flutter but I understand the idea behind it, similarities with react and general OOP
