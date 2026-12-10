# Git provenance audit

Date: 2026-12-10 · Repository: `salemnopturn/bananaflix` · Branch: `main`

## Scope

- Upstream history imported from `OpalPlayer/OpalPlayer`.
- Authors, committers, trailers and automated attribution.
- The new BananaFlix commits.
- No history rewrite, force push or author reassignment was performed.

## Method

```sh
git log --format='%an <%ae>' | sort | uniq -c | sort -rn
git log --format='%b' | grep -i 'Co-authored-by'
git log --all --format='%H %an %s %b' | grep -i 'claude\|anthropic'
git log --oneline --decorate -10
git remote -v
```

## Upstream history

- Commits at audit time: **1,052** total, including **24** BananaFlix commits after
the upstream baseline `a56c777f`.
- Authors found:

| Author identity | Commits | Classification |
| --- | ---: | --- |
| debpalash `<polashdeb@gmail.com>` | 481 | Upstream author |
| Palash Debnath `<4178343+debpalash@users.noreply.github.com>` | 331 | Upstream author (GitHub noreply) |
| debpalash `<4178343+debpalash@users.noreply.github.com>` | 142 | Upstream author (GitHub noreply) |
| debpalash `<tapudattaht@gmail.com>` | 64 | Upstream author (alternate email) |
| Palash Debnath `<polashdeb@gmail.com>` | 7 | Upstream author |
| debpalash `<pacerobertb@gmail.com>` | 3 | Upstream author (alternate email) |

All six identities belong to the upstream maintainer. No contributor identity was
invented, removed or reassigned.

## Claude / Anthropic attribution

**Evidence:** 429 `Co-Authored-By: Claude …` trailers appear in upstream commit
messages (Claude 4.7, 4.8, 5 and Fable 5 variants). Upstream also contains a
commit that adds a gate against AI attribution in future commits
(`a5545dff…`, “test(build): fail the gate on AI attribution in a commit”).

**Classification:** tool attribution in inherited commit trailers. The trailers
are not human authorship claims by BananaFlix, and no Claude/Anthropic identity
appears as an author or committer. They are preserved as part of upstream history,
not rewritten.

**Conclusion:** the presence of Claude/Anthropic strings is explained by
`Co-Authored-By` trailers generated during upstream development. It is not
evidence of a false human identity or a compromised repository.

## New BananaFlix commits

- Fork commits were originally created by
  `salemnopturn <258506052+salemnopturn@users.noreply.github.com>`.
- New migration commits use the authorized organization operator
  `XjonathandebritoX <96991451+XjonathandebritoX@users.noreply.github.com>`.
- No existing author or committer was rewritten.
- No AI co-author trailers are added.
- The fork preserves the upstream `main` history; subsequent commits are ordinary
  BananaFlix changes.
- `origin` = `https://github.com/BananaFlix-Media/bananaflix.git`;
  `previous-origin` = historical URL (currently unavailable);
  `upstream` = `https://github.com/OpalPlayer/OpalPlayer`.

## Corrections

- No published history was rewritten.
- No commits were deleted.
- No authorship was changed.
- The only identity correction is for future commits: the owner's confirmed
  GitHub identity replaces upstream author identities.

## Limitations

- GitHub may display co-author avatars for preserved upstream commits; that is
  expected and correct.
- A full signed-commit verification was not performed; upstream commits are not
  all signed.
- This audit does not infer nationality or any personal attribute from an email
  address or profile.

## Migration note (2026-12-10)

This audit records the original personal-repository state and the later
migration. The official repository is now
`https://github.com/BananaFlix-Media/bananaflix`; the old remote is retained as
`previous-origin` but stopped resolving after the migration push. The new
repository contains the full commit graph (1,052 commits) and all 34 tags. The
old URL in this document is historical evidence, not the current destination.
