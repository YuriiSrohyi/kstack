# Red flags

Six design red flags that an agent contributor makes worse. An agent copies the first pattern it finds and takes the shortest path that compiles, so a flag left in the code gains a caller with every change. Uses the vocabulary in [SKILL.md](SKILL.md): **module**, **interface**, **implementation**, **depth**.

**Screen** the code a design touches, and each candidate design, in two passes:

1. **Depth.** Run the **deletion test** from SKILL.md on every module the design adds or reshapes, and say what it shows: what the interface hides, and where that complexity would land without the module. This pass catches shallow modules and pass-through methods.
2. **The six flags** below.

The screen is done when the design states each module's depth, and every flag is either named, with where it is and its structural fix, or listed as clear. A flag the design doesn't fix is still named, as follow-up work.

## Information leakage

Several modules depend on the same internal decision. A representation, policy, or protocol detail appears in more than one place, so changing it takes coordinated edits. A public re-export of a transport or wire type is leakage too.

**Fix:** give the decision one module, and have the others ask it. Parse external data into domain types behind the interface. Keep storage schemas, framework objects, and protocol details inside the implementation.

## Temporal decomposition

Modules are organised by execution order instead of by the knowledge they own. Separate load, validate, transform, and save stages repeat one representation and its invariants across several interfaces.

**Fix:** group code around domain knowledge and ownership. Methods that run at different times belong to one module when they protect the same decisions.

## Split ownership

More than one module writes the same state, or keeps its own copy of it. An agent that edits one writer can't see the others, so their rules diverge.

**Fix:** give each piece of state one owner. Other modules read it, or ask the owner to change it.

## Two ways to do one task

The design supports more than one way to do the same task. An agent copies whichever way it finds first, so every way keeps gaining callers.

**Fix:** keep one way. Move callers off the others and delete them in the same change. Across a public or network interface, the old way keeps serving until no deployed caller uses it ([API-DESIGN.md](API-DESIGN.md)).

## Importable internals

A caller can import a module's internals. An agent takes the shortest path that compiles, so it imports them directly and they become part of the interface.

**Fix:** make internals unreachable from outside the module, so an import from outside fails the build.

## Hand-synced list

Two or more places list the same items, and adding an item means editing every list. An agent that sees one list updates only that one.

**Fix:** keep one list and derive the others from it. If a list can't be derived, make the build fail when the lists disagree.
