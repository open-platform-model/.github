# Design

## The list of repos is explicit

`has_major_branches` names the five repos. A rule for every repo of the org was considered and
rejected: a branch named `v1` in a repo with no protection for that name would then be trusted.

## The major comes from the tag

The tag is matched as an optional lower-case prefix that ends in `-`, then `v`, then the digits up to
the first dot. The branch is always `v` and those digits, with no prefix, because each repo has one
major branch for all of its trains. The controller and its install module therefore share a major.

## What the tests catch and miss

The suite catches a tag on the branch of another major, a repo outside the list, a wrong prefix and a
branch fetch that is not needed. It does not check that GitHub protects a branch: the resolver holds
no token.
