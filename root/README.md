# Special Files

This directory contains files that `chezmoi` cannot normally manage.  
They are placed using scripts in `home/.chezmoiscripts`.
Files ending in `.tmpl` are rendered with `chezmoi`'s and placed without the suffix.

- `./home/$USER` - Home-relative files that are placed behind a symlink.
- Everything else - Files that require root access,
  placed relative to `/` (or `$PREFIX` on Termux).
