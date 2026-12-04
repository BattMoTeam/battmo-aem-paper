function repoRoot = getRepoDir()
%GETREPODIR Root directory of this repository.
%
%   repoRoot = getRepoDir()
%
%   Returns the directory holding reproduce.m, README.md and the BattMo
%   submodule

    repoRoot = fullfile(fileparts(mfilename('fullpath')), '..');
end
