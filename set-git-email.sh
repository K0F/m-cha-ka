#!/bin/sh
set -e
git config --global user.name "Krystof Pesek"
git config --global user.email "kof86@pm.me"
git config --global --get-regexp '^user\.'
