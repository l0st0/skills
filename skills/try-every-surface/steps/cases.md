# Derive the cases

Name the **personas** the change touches, in the project's own terms: its glossary, or else the role names in its code. When it's unclear which, take every persona.

Number the **cases** C1 to CN, without gaps; the IDs carry through to the report. Each case has:

- **persona**
- **surface**: the one that persona uses, the app's interface for people and the API or CLI for developers. Drop to stored data, messages or logs only when the criterion is about them or nothing higher shows it.
- **entry point** and **steps**, each naming what a person acts on as the surface labels it (a button's text, a field's label), so the walker finds it without opening source
- **given**: the records the case needs to show anything, and how to **arrange** them. A pass over missing data proves nothing. Arrange a given the cheapest way the guide's Data names (a seed, a query, a signed command, the API), so the walker's clicks go to the steps under test: a state clicked through other screens costs the walker a turn per click. Time is a given too: a case about an expiry, a schedule or a rate window moves the clock the way Data names (a shifted timestamp, a shortened setting), since a walker waiting in real time holds up the whole run.
- **expected**
- **before**, for a case ending on a screen (a page, an app view, a terminal UI) the **baseline** also shows: the walker captures it there too, so the report shows what the change did to it. One before per screen and state: where cases end on the same screen in the same state (a text and a style on one footer), only the first gets a before, and the others name it (`before: as C2`) so their accessibility audit compares against its before.
- **covers**: the acceptance criterion or diff hunk it checks

With a spec, every acceptance criterion maps to cases or is **unobservable**: no surface can show it, and every behaviour-changing hunk no criterion covers is **beyond the spec**: listed for the report, left unwalked. Without one, every diff hunk that changes behaviour maps to cases. An app-wide criterion sweeps every screen, endpoint or form factor; every other gets the cases that show it.

Defects cluster at the **edges**. Where the change accepts, compares or renders a value, add cases at its edges: the boundary itself and either side of it, empty, malformed, impossible (a 30 February), and markup or other characters the surface treats specially. Where it changes state, add cases that repeat the action (a double submit), act on stale state (a tab left open while the record changed elsewhere), run from two sessions at once, and stop midway (a reload, the back button). Where it changes an error path, add cases for the neighbouring errors it left alone. Where the change touches code that guards access, add a regression case for who must still be refused. Where it adds a screen, add a case that opens it as its persona first meets it and checks everything it shows, progress and every way on and out (back, help, log out) included, then opens it again once the flow has moved past it.

The expected's claim comes from the input. Each app fact under it (a route, a param, a breakpoint, when a form validates, what a form factor hides) comes from code outside the diff, the route table or the local testing guide, and cites that source, so a wrong inference is caught by reading. Each expected is one only the change produces, since one the default branch also produces passes either way. It is something the surface shows, such as a reply, a header or a value, because a silent fallback shows no error either. The exception is a **regression** case: behaviour the change must keep, marked as one.

Done when every case has all its fields (before where it applies), every app fact cites a source, every expected is change-only or a regression and names what the surface shows, and every criterion or behaviour-changing hunk is mapped or listed beyond the spec. An app fact no source settles goes to the user before dispatch.
