# Older specs

Only for a project whose setup has Older specs on.

- **A spec with tickets** as sub-issues is built whole, like any other: every open ticket, in blocking order, on one branch, named in its commits as `Refs #<ticket>`. A ticket is done when it is closed or its commits are on the branch, the last one they name only when its work is whole. Go on with the branch that holds the spec's commits; its integration branch is the base, never where you commit. Leave out the tickets labelled `ready-for-human`, which are `/dev-ship`'s or the user's, and those waiting for one. Comment on each ticket as SKILL.md's step 4 says. A closing walk, axe scan or finish review a ticket asks for is the verifier's: name the ticket in its prompt, for the record's `Tickets:` line.
- **One ticket** given by number: read its spec too, and build only that ticket.
- **A `## Parts` checklist**: build the next unticked part, and land it before the next. When Done when still speaks for a part that landed, stop and name `/dev-spec #<n>`, which plans the next one.
