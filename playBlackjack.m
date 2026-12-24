function app = playBlackjack(varargin)
% playBlackjack Launch the MATLAB Blackjack app from the repository root.
%
%   playBlackjack          Launches an interactive BlackjackApp window.
%   app = playBlackjack()  Returns the BlackjackApp instance (useful for testing).
%   app = playBlackjack(fixedDeck)
%                          Launches with a deterministic 52-card draw order
%                          (vector of indices 1..52 or card codes such as
%                          {'C3','D3',...}) for repeatable test runs.
%   app = playBlackjack(fixedDeck, fastMode)
%                          Set fastMode = true to skip animation pauses
%                          during automated UI tests.

repoRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(repoRoot, 'src'));

app = BlackjackApp(varargin{:});

if nargout == 0
    clear app
end
end
