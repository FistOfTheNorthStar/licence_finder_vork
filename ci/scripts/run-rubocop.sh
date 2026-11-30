#!/bin/bash -e

cd LicenseFinder

gem update --system
bundle install

echo "Running Rubocop ..."
bundle exec rubocop --plugin rubocop-performance
