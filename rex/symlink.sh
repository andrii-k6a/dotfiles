#!/usr/bin/env bash

rm -f ~/.config/rex/init.lua
mkdir -p ~/.config/rex
ln -s $(pwd)/init.lua ~/.config/rex/init.lua
