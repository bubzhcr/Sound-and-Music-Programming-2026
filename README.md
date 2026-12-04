# Mood Garden

Hannah Royal / UP2307055: Sound and Music Programming (M23952)
GitHub: https://github.com/bubzhcr/Sound-and-Music-Programming-2026



Mood Garden is calm, generative background music made in SuperCollider. You pick a mood, and it plays music with its own instruments, chords and background sounds, such as rain, birds or waves. You don't need to know any music theory, because it can't play a wrong note,



AI use: Partial use of AI in code, clearly commented, used as guidance to help debug and import code, mainly used to translate an FL Studio composition into SuperCollider Code.



## 1\. How to use it

You need SuperCollider 3.13 or newer. No other software or audio files are needed, as my code does not RELY on FL Studio MIDI sources.

1. Extract the zip. Don't open the file from inside the zip.
2. Open `code/mood\_garden.scd` in SuperCollider.
3. Click inside the big brackets and press **Ctrl+Enter** (**Cmd+Enter** on Mac).
4. When "Mood Garden ready!" appears in the post window along with the server being booted, which is indicated by GREEN coloured text, the window opens.
5. Pick a mood from the drop-down and press **Play**.
6. Move the sliders:

   * **Brightness**: clearer or more muffled sound, background high- or low-pitched synth.
   * **Notes**: how busy the melody is
   * **Tempo**: speed, ranging from 40 bpm to 120 bpm
   * **Space**: how much reverb
   * **Volume**: overall level of how much you can hear.
7. Press **Stop**, or close the window, to stop the music.

If you press Ctrl+., the reverb is deleted, so run the file again.



**The 6 moods:**

* Rainy Evening: piano, rain
* Midnight Dream: bells, wind
* Morning Bloom: piano arpeggio, birds
* Autumn Walk: plucked guitar, wind
* Ocean Drift: soft flute-like sound, waves
* Firefly Night: twinkly bells, crickets



## 2\. Who it's for and evaluation

**Who it's for:** students who want calm background music while studying but don't understand music theory. The job they "hire" it for is calm music that matches their mood, without needing any skills or understanding of music theory.

**Why:** around 60% of students listen to music while studying. Calm instrumental music and nature sounds can help block distractions, and music without lyrics is better for focus. My main inspiration was Apple Background Sounds, which plays rain, ocean and white noise to help people focus or rest (Apple, 2021). Mood Garden adds actual music to that idea.



**Design choices for this user:**

* Moods instead of music settings
* No wrong notes possible
* Instrumental only, with nature sounds
* Simple slider names



This makes it high usability but low expressivity, on purpose: easy for beginners, limited for experts.



**Against my proposal aims:**

* **Music with chords, melodies and mood presets: met.** There are 6 moods, and the melody is made up live, so it never repeats exactly.
* **A simple interface to control the music: met.** One window, one menu and five sliders, which work while the music plays.
* **A visual garden: NOT met :(.** I focused on getting the sound working first, as my proposal feedback suggested; connecting SuperCollider as a bridge to P5.js to create a visual environment was an extended challenge out of my reach within the time frame given.
* **Easy-to-understand controls: partly met.** The labels are simple, but I didn't test them with multiple users; this was only shown to 2 people.

**Against research:** Mood Garden follows the advice to use calm, instrumental music and nature sounds (Meyers, n.d.). However, one study found that background music made people faster but less accurate at decision tasks, whether it was slow or fast (Young, 2022). That study only used one piece of classical music, so it may not apply to ambient music like mine. Even so, it means I can't claim Mood Garden makes studying better. It only offers the kind of music that's least distracting. Also, everyone likes different study music, so 6 fixed moods won't suit everyone.

**Limitations and next steps:**

* No visual garden yet. I would build one in p5.js and connect it with OSC.
* Not tested with multiple students, only briefly shown to one.
* No way to save your own mood as a composition.
* A study timer, like Apple's, would be a useful addition (Apple, 2021).



## 3\. Influences

* **Apple Background Sounds:** my main inspiration. Simple ambient sounds with a volume control, but no music (Apple, 2026).
* **FL Studio:** a professional music program. It showed me how complicated music tools can be for beginners, so I kept Mood Garden to one simple window. I also exported my moods as MIDI and opened them in FL Studio to hear each part separately.
* **Generative music:** music made by rules rather than written note by note, so it keeps changing.
* **NIME:** Mood Garden is closer to a generative tool than a copy of a traditional instrument.



## 4\. Implementation process

**Background sounds (around 29 Oct):** I got the idea for rain, wind and wave sounds from Apple's Background Sounds feature (Apple, 2026). I read that calm background music can help with focus and study (Meyers, n.d.). I also read that it can affect how we think and behave (Young, 2022), so I kept the sounds soft and added sliders so the user can change them.



**Getting started (5–9 Nov):** After my proposal feedback on 3 Nov, I made the project smaller. I focused on getting the sound working first and left the garden and p5.js as extras if I had time. I was new to SuperCollider, so I watched tutorials. Thoughtbot (2018) helped me understand SynthDefs and how SuperCollider makes sound. I tried small bits of code from it and the SuperCollider documentation to see what they did.



**Composing in FL Studio (around 7-9 Nov):** I'm more confident in FL Studio, so I wrote the chords and melody ideas for my moods there first. That let me decide how each mood should sound before worrying about code.



**Turning it into code:** the 6-file version (around 11 Nov): I asked Claude to turn my FL Studio composition into SuperCollider code. The first thing it gave me was a 6-file version. It worked, but it was too complicated, and I couldn't explain how it worked, so I rejected it.



**Simplifying (around 11–12 Nov):** I asked for simpler versions. I tried a 2-mood version, then a 3-mood one, and finally went with all 6 moods in one file. I learned the important parts as I went, like Pbind for playing chords and notes, and sending every sound through one reverb with a bus, which my feedback suggested.



More variety and testing **(around 13–26 Nov)**: The moods sounded too similar and too quiet, so I asked for different instruments and background sounds for each mood and turned the volume up. Testing found some bugs, and all of them were fixed:

* the pentatonic scale broke the octave maths
* switching moods could crash it
* some moods were louder than others



* **"SynthDef not found" (15 Nov):** the music tried to play before the server was ready. I fixed it by using s.waitForBoot {} and s.sync.
* **Forgetting the " \~ " (17 Nov):** I got Variable 'mood' not defined because I typed mood instead of \~mood. I learned that \~ makes a variable I can use anywhere.
* **Polishing and comments (19–30 Nov):** I tidied the code and rewrote the comments in my own words so I can explain every line.
* **The window wouldn't open (around 27 Nov):** the GUI gave an error. Eli Fieldsteel's YouTube tutorial (in the references) helped me understand windows and sliders, and I fixed it with {}.defer.
* **Music kept playing after closing the window (28 Nov):** I added win.onClose = {\~stop.value} so closing the window stops the music. (by fading it out gradually)
* **My own bug (1 Dec):** while rewriting comments, I deleted a } by accident and got lots of errors. I found it and fixed it.



**Main decisions**

* Composing in FL Studio first: I could focus on the music before the code.
* Rejected the 6-file version and used one file: I need to understand and explain all of it.
* Made sounds instead of using recordings: no audio files, and the sliders can change the tone.
* One reverb for everything: less work for the computer.
* Every note comes from the scale, so it never plays a wrong note.
* SuperCollider GUI interface window instead of p5.js: simpler for a beginner and fits the time I had.
* Easy controls: a drop-down and a few sliders, so people can make music without knowing music theory. This links to Morreale et al. (2014), who say interfaces should be designed around the user's experience.



## 5\. References

Anthropic. (2026). *Claude* (Opus 5.5) \[Large language model]. https://claude.ai

Apple. (2026, May 19). *Use Background Sounds to help with sleep, focus and more*. Apple Support. https://support.apple.com/en-gb/109346

Image-Line. (2026). *FL Studio* (Version 26.1.7) \[Computer software]. https://www.image-line.com

Meyers, L. (n.d.). *The sound of study: Using music to boost your learning*. Youth Music. https://www.youthmusic.org.uk/resources/sound-study-using-music-boost-your-learning

Morreale, F., De Angeli, A., \& O'Modhrain, S. (2014). Musical interface design: An experience-oriented framework. *Proceedings of the International Conference on New Interfaces for Musical Expression*, 467–472. https://doi.org/10.5281/zenodo.1178879

SuperCollider. (n.d.-a). *SuperCollider* (Version 3.14.1) \[Computer software]. https://supercollider.github.io

SuperCollider. (n.d.-b). *SuperCollider documentation*. https://docs.supercollider.online/

Young, E. (2022, April 26). *Background music can make us less cautious*. BPS Research Digest. https://www.bps.org.uk/research-digest/background-music-can-make-us-less-cautious

**Tutorials I watched:**

Thoughtbot. (2018). Making Music with SuperCollider (Edward) \[Video]. YouTube. https://www.youtube.com/watch?v=vzspylL9Bh0

Eli Fieldsteel. (2015). SuperCollider Tutorial: 14. GUI \[Video]. YouTube. https://www.youtube.com/watch?v=W2D\_PzOVfT0

