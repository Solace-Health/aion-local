# aion-cortex-ui

A Pharo client for agent sessions.

> This was a starting point. The next attempt is on
> [Glamorous Toolkit](https://gtoolkit.com), because it may have a better
> user experience.

## What is here

A Pharo 14 image set up as a studio:

- **Tatami**, a tiling window manager with workspaces.
- **Vim keys** in the code editors.
- **Genie**, a server through which an agent can work in the running image.
- **A font picker**, with Google Sans as the fonts the image is built with.

## Building

The flake provides the Pharo VM. With direnv, `pharo` and `pharo-ui` are on
the path inside this directory.

Load the Studio into a Pharo 14 image, which saves the image, then open it:

    pharo <image> st --quit load.st
    pharo-ui <image>
