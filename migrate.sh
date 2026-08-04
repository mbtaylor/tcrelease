#!/bin/sh

# Script used to migrate legacy individual CVS repositories that built
# STIL, STILTS and TOPCAT releases and web pages to a single git repository.
# Note that the legacy topcat CVS repository was named "topcatwww" -
# I just temporarily renamed that directory to "topcat" while running
# this script.

# This script first exports each legacy CVS repository to a corresponding
# new git repository, then merges them into a new target git repository.
# The alternative approach of doing a single export (since the CVS repos
# all have the same parent directory anyway) at least naively ought to work,
# but when I tried it cvs-fast-export gave me exported git repos with
# lots of branches and few tags, when what I want is a single branch
# and many tags - the approach here seems to manage that.

cvsdir=/home/mbt/cvs
targetdir=/mbt/data/cvs/w
jointrepo=tcrelease
repos="stil stilts topcat"

# Use cvs-fast-export (available in Ubuntu) to convert the three individual
# CVS repositories to corresponding git versions.
# Files in each repo are also in a repo-specific subdirectory
# to avoid conflicts when they get merged later on.
# That's what the "-s ''" flag on cvs-fast-export is for.
if test "1"
then
   for repo in $repos
   do
      echo
      echo $repo
      cd $cvsdir
      find $repo -name \*,v | cvs-fast-export -s '' -p >${targetdir}/${repo}.fi
      cd ${targetdir}
      rm -rf $repo
      git init $repo
      cd $repo
      git fast-import <../${repo}.fi
      rm ../${repo}.fi
      git checkout master
   done
fi

# Combine the exported git repos into a single new one.
# There is a legacy branch for each of the input ones, and they are
# all merged onto the main branch of the new one.
if test "1"
then
   cd $targetdir
   rm -rf $jointrepo
   git init $jointrepo
   cd $jointrepo
   git commit --allow-empty -m "Initial commit"
   git tag init
   for repo in $repos
   do
      git remote add $repo ../$repo/.git
      git fetch $repo
      git branch ${repo}-legacy ${repo}/master
      git merge --allow-unrelated-histories ${repo}-legacy \
                -m "Merge branch from legacy CVS repository $repo"
   done
fi

