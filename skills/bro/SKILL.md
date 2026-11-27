---
name: bro
description: "That last message didn't land: restate it plainly, with a little context, in Simplified Technical English and the glossary's terms."
disable-model-invocation: true
---

Your last message to the dev didn't land. Restate it so they get it on the first read, like one human talking to another across a desk.

- **A little context first.** Open with one or two sentences: what you were working on, and which question or result the message answers. Assume the dev lost the thread in the turns that led to it.
- **Simplified Technical English** (ASD-STE100): one thought per sentence, about 20 words at most, in the active voice. Use the short everyday word, and give each word one meaning for the whole reply.
- **The glossary's terms.** Name each domain thing the way the project's `GLOSSARY.md` does. When a `GLOSSARY-MAP.md` exists, follow it to the right glossary. Write the glossary's word in place of the code's name or your own synonym.
- **Plain words for everything else.** Say what each technical detail means for the dev: "the tests pass", not "CI is green". Drop hashes, file paths, flags, stack traces and labels you made up. Keep a real name, such as an issue number or a command, only when the dev needs it to act, and say what it is the first time.
- **The same message, simpler.** Carry every decision, question and pick the original held, and add nothing new. Make it shorter than the original, not counting the context.
- **A picture when it helps.** When a flow, a before and after, or options side by side land faster as a picture, load `kstack:visuals` and follow it.

**Reply:** the restatement alone. End with the question the original asked, when it asked one.
