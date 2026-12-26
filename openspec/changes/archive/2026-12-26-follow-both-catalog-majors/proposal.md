## Why

catalog_opm releases two majors since 5.0.0. The cascade code takes every catalog release for major 4, and the cli now pins catalog 5 in its templates and catalog 4 in its test trees.

## What Changes

- The pair of a catalog release names the catalog at the major of its tag.
- The breaking check knows the catalog at every major.
- The mirror of the cli's pin report has a row for each catalog major, and the recorded files of the cli follow.

### Callers

A receiver gets the pair when its pin of this repo moves. Until then its task ignores a catalog 5 version as one of another major, and nothing fails.

### Owner steps

This change merges before the cli change that moves the two catalog lanes. The cli change moves the cli's pin of this repo in the same pull request. Between the two merges the daily mirror drift check of the cli is red.

## Enhancement

None.
