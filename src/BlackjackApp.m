classdef BlackjackApp < matlab.apps.AppBase
    % BlackjackApp Single-deck MATLAB Blackjack app built on AppBase.
    %
    % Originally developed as a collaborative Engineering Problem Solving
    % final project by CL, IC (Isaias Campiz), and EH (original submission
    % preserved in archive/OneHandSplit.mlapp and commit ed3faad).
    %
    % This version in src/ was refactored afterward with AI assistance to
    % live as a plain-text AppBase class, fix gameplay and state bugs,
    % remove fixed card-slot caps, and add dealer blackjack checks,
    % automatic second cards on splits, and deterministic test hooks.

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure             matlab.ui.Figure
        Background           matlab.ui.control.Image

        % Top-left HUD controls
        ThemesDropDownLabel  matlab.ui.control.Label
        ThemesDropDown       matlab.ui.control.DropDown
        Label                matlab.ui.control.Label
        PlayerMoney          matlab.ui.control.NumericEditField
        BetLabel             matlab.ui.control.Label
        CurrentBet           matlab.ui.control.NumericEditField
        ClearBet             matlab.ui.control.Button
        ReloadBankroll       matlab.ui.control.Button

        % Chip controls
        ChipsLabel           matlab.ui.control.Label
        Five                 matlab.ui.control.Image
        Ten                  matlab.ui.control.Image
        Twentyfive           matlab.ui.control.Image
        Hundo                matlab.ui.control.Image

        % Dealer components
        Dcard1               matlab.ui.control.Image
        Dcard2               matlab.ui.control.Image
        DealerLabel          matlab.ui.control.Label
        DealerTotal          matlab.ui.control.NumericEditField

        % Center status banner
        Message              matlab.ui.control.Label

        % Player single-hand components
        PlayerLabel          matlab.ui.control.Label
        PlayerTotal          matlab.ui.control.NumericEditField
        Card1                matlab.ui.control.Image
        Card2                matlab.ui.control.Image
        DDCard               matlab.ui.control.Image

        % Player split-hand labels
        SplitHand1Label      matlab.ui.control.Label
        SplitHand2Label      matlab.ui.control.Label

        % Action buttons
        Deal                 matlab.ui.control.Button
        HIT                  matlab.ui.control.Button
        STAND                matlab.ui.control.Button
        DoubleDown           matlab.ui.control.Button
        Split                matlab.ui.control.Button
    end

    properties (Access = private)
        % Asset root directory and responsive scale factor
        assetsDir = ''
        uiScale = 1
        fastMode = false

        % All 52 cards in deck: {filename, value}
        cards = { ...
            'C2.png', 2;  'C3.png', 3;  'C4.png', 4;  'C5.png', 5; ...
            'C6.png', 6;  'C7.png', 7;  'C8.png', 8;  'C9.png', 9; ...
            'C10.png', 10; 'CJ.png', 10; 'CQ.png', 10; 'CK.png', 10; 'CA.png', 11; ...
            'D2.png', 2;  'D3.png', 3;  'D4.png', 4;  'D5.png', 5; ...
            'D6.png', 6;  'D7.png', 7;  'D8.png', 8;  'D9.png', 9; ...
            'D10.png', 10; 'DJ.png', 10; 'DQ.png', 10; 'DK.png', 10; 'DA.png', 11; ...
            'H2.png', 2;  'H3.png', 3;  'H4.png', 4;  'H5.png', 5; ...
            'H6.png', 6;  'H7.png', 7;  'H8.png', 8;  'H9.png', 9; ...
            'H10.png', 10; 'HJ.png', 10; 'HQ.png', 10; 'HK.png', 10; 'HA.png', 11; ...
            'S2.png', 2;  'S3.png', 3;  'S4.png', 4;  'S5.png', 5; ...
            'S6.png', 6;  'S7.png', 7;  'S8.png', 8;  'S9.png', 9; ...
            'S10.png', 10; 'SJ.png', 10; 'SQ.png', 10; 'SK.png', 10; 'SA.png', 11};

        % Single-deck state (22-card reserve guarantees any split round fits in 1 shuffle)
        deckOrder = zeros(1, 52)
        nextCardIndex = 1
        deckInitialized = false
        useFixedDeck = false
        minRoundReserve = 22
        minBet = 5

        % Dynamic hit/split/double-down card image handles (no artificial UI slot cap)
        dealerHitImgs = matlab.ui.control.Image.empty(1, 0)
        playerHitImgs = matlab.ui.control.Image.empty(1, 0)
        split1CardImgs = matlab.ui.control.Image.empty(1, 0)
        split2CardImgs = matlab.ui.control.Image.empty(1, 0)
        splitDoubleImgs = matlab.ui.control.Image.empty(1, 0)

        % Single-hand state
        handTotal = 0
        aces = 0

        % Theme state
        CurrentCardBack = ''
        CurrentThemeColor = [0.1059 0.4510 0.0824]

        % Dealer state
        dealerHandTotal = 0
        dealerAces = 0
        dealerHoleCardIdx = 0

        % Betting & round state
        BetAmount = 0
        playingHands = 1          % 1 = normal hand, 2 = split hands
        roundActive = false
        isBusy = false
        messageToken = 0

        % Split state
        activeHand = 1            % 1 = split hand 1 (left), 2 = split hand 2 (right)
        sTotals = [0 0]
        sAces = [0 0]
        sBet = [0 0]
        sBust = [false false]

        % Stores the player's first two cards in case of a split
        startingCardFiles = {'', ''}
        startingCardValues = [0 0]
    end

    % Private game logic & UI helpers
    methods (Access = private)

        function p = assetPath(app, varargin)
            % Resolve a path inside the repository's assets/ folder.
            p = fullfile(app.assetsDir, varargin{:});
        end

        function wait(app, seconds)
            % Pause for UI pacing unless fastMode is enabled for tests.
            if ~app.fastMode
                pause(seconds);
            end
        end

        function txt = formatDollars(~, amount)
            % Format whole dollars without trailing .00, keep cents when present.
            if abs(amount - round(amount)) < 1e-9
                txt = sprintf('$%d', round(amount));
            else
                txt = sprintf('$%.2f', amount);
            end
        end

        function pos = scaledPos(app, x, y, w, h)
            % Scale a 1000x750 design rectangle to fit the active display.
            pos = max(1, round([x y w h] * app.uiScale));
        end

        function fs = scaledFont(app, baseSize)
            % Scale font size cleanly alongside the figure scale factor.
            fs = max(9, round(baseSize * app.uiScale));
        end

        function shuffleDeck(app)
            % Initialize a fresh 52-card deck without touching global rng
            % when running with a fixed test deck.
            if ~app.useFixedDeck
                app.deckOrder = randperm(52);
            end
            app.nextCardIndex = 1;
            app.deckInitialized = true;
        end

        function remaining = remainingCards(app)
            if ~app.deckInitialized
                remaining = 0;
            else
                remaining = length(app.deckOrder) - app.nextCardIndex + 1;
            end
        end

        function cardIdx = drawCard(app)
            % Draw the next card index from the initialized deck.
            if ~app.deckInitialized || app.nextCardIndex > length(app.deckOrder)
                app.shuffleDeck();
            end
            cardIdx = app.deckOrder(app.nextCardIndex);
            app.nextCardIndex = app.nextCardIndex + 1;
        end

        function order = parseFixedDeck(app, deckSpec)
            % Accept either a numeric vector of card indices (1..52) or
            % card codes such as {'C3','D3','C10',...}. If fewer than 52
            % cards are listed, append the remaining unused cards in order.
            if isnumeric(deckSpec)
                given = double(deckSpec(:)');
            else
                codes = cellstr(deckSpec);
                given = zeros(1, length(codes));
                for k = 1:length(codes)
                    token = strtrim(codes{k});
                    if ~endsWith(token, '.png', 'IgnoreCase', true)
                        token = [token '.png']; %#ok<AGROW>
                    end
                    matchIdx = find(strcmpi(app.cards(:, 1), token), 1);
                    if isempty(matchIdx)
                        error('BlackjackApp:InvalidCard', ...
                            'Unknown card code in fixedDeck: %s', codes{k});
                    end
                    given(k) = matchIdx;
                end
            end

            if isempty(given) || any(~isfinite(given)) || any(given ~= floor(given)) || ...
                    any(given < 1 | given > 52) || length(unique(given)) ~= length(given)
                error('BlackjackApp:InvalidDeck', ...
                    'fixedDeck must contain unique finite integer card indices in 1..52.');
            end

            rest = setdiff(1:52, given, 'stable');
            order = [given rest];
        end

        function [total, aceCount] = adjustForAces(~, total, aceCount)
            % Convert Aces from 11 to 1 as needed to avoid busting.
            while total > 21 && aceCount > 0
                total = total - 10;
                aceCount = aceCount - 1;
            end
        end

        function rotatedImg = loadRotatedCardImage(app, cardFile)
            % Load a card PNG, blend transparent corners with felt color,
            % and rotate 90 degrees counterclockwise for Double Down.
            imgPath = app.assetPath('cards', cardFile);
            [rgb, ~, alpha] = imread(imgPath);
            if ~isempty(alpha)
                alphaMask = double(alpha) / 255;
                bgColor = reshape(app.CurrentThemeColor * 255, 1, 1, 3);
                blended = double(rgb) .* alphaMask + bgColor .* (1 - alphaMask);
                rgb = uint8(round(blended));
            end
            rotatedImg = rot90(rgb, 1);
        end

        function img = createCardImage(app, cardFile)
            % Dynamically create a card uiimage above the table felt.
            img = uiimage(app.UIFigure);
            img.ImageSource = app.assetPath('cards', cardFile);
            img.Visible = 'on';
        end

        function layoutSingleRowFan(app, extraImgs, yPos)
            % Position hit cards cleanly to the right of Card2/Dcard2 (x=555),
            % compressing spacing automatically on long hands so all cards fit.
            count = length(extraImgs);
            if count == 0
                return;
            end

            startX = 610;
            maxLeftX = 845; % right edge <= 950 on 1000px canvas
            if count == 1
                step = 0;
            else
                step = min(36, floor((maxLeftX - startX) / (count - 1)));
            end

            for k = 1:count
                extraImgs(k).Position = app.scaledPos(startX + (k - 1) * step, yPos, 105, 150);
            end
        end

        function layoutSplitFan(app, hand)
            % Position split cards cleanly within each hand's lane,
            % compressing spacing automatically on long hands (>5 cards).
            if hand == 1
                imgs = app.split1CardImgs;
                startX = 210;
                maxLeftX = 450; % right edge <= 555 (35px clear before Hand 2)
            else
                imgs = app.split2CardImgs;
                startX = 590;
                maxLeftX = 850; % right edge <= 955
            end

            count = length(imgs);
            if count == 0
                return;
            end
            if count == 1
                step = 0;
            else
                step = min(38, floor((maxLeftX - startX) / (count - 1)));
            end

            for k = 1:count
                imgs(k).Position = app.scaledPos(startX + (k - 1) * step, 166, 105, 150);
            end
        end

        function clearDynamicCards(app)
            % Delete all dynamically created hit, split, and split-double card components.
            groups = {app.dealerHitImgs, app.playerHitImgs, ...
                app.split1CardImgs, app.split2CardImgs, app.splitDoubleImgs};
            for g = 1:length(groups)
                arr = groups{g};
                for k = 1:length(arr)
                    if isvalid(arr(k))
                        delete(arr(k));
                    end
                end
            end
            app.dealerHitImgs = matlab.ui.control.Image.empty(1, 0);
            app.playerHitImgs = matlab.ui.control.Image.empty(1, 0);
            app.split1CardImgs = matlab.ui.control.Image.empty(1, 0);
            app.split2CardImgs = matlab.ui.control.Image.empty(1, 0);
            app.splitDoubleImgs = matlab.ui.control.Image.empty(1, 0);
        end

        function hideExtraCards(app)
            % Clear dynamic card fans and hide double-down overlay.
            app.clearDynamicCards();
            app.DDCard.Visible = 'off';
        end

        function revealDealerHoleCard(app)
            % Flip the dealer's face-down hole card and update the dealer score.
            if app.dealerHoleCardIdx <= 0
                return;
            end
            holeCardFile = app.cards{app.dealerHoleCardIdx, 1};
            holeCardVal = app.cards{app.dealerHoleCardIdx, 2};
            app.Dcard2.ImageSource = app.assetPath('cards', holeCardFile);
            app.dealerHandTotal = app.dealerHandTotal + holeCardVal;
            if holeCardVal == 11
                app.dealerAces = app.dealerAces + 1;
            end
            [app.dealerHandTotal, app.dealerAces] = ...
                app.adjustForAces(app.dealerHandTotal, app.dealerAces);
            app.DealerTotal.Value = app.dealerHandTotal;
        end

        function showMessage(app, msgText, fontSize)
            % Show a centered status message with an explicit font size.
            app.messageToken = app.messageToken + 1;
            app.Message.FontSize = app.scaledFont(fontSize);
            app.Message.Text = msgText;
            app.Message.Visible = 'on';
        end

        function showTimedMessage(app, msgText, fontSize, durationSec)
            % Show a temporary message without clobbering newer messages.
            app.showMessage(msgText, fontSize);
            myToken = app.messageToken;
            app.wait(durationSec);
            if ~isvalid(app) || ~isvalid(app.UIFigure)
                return;
            end
            if app.messageToken == myToken
                app.Message.Visible = 'off';
            end
        end

        function setChipsEnabled(app, state)
            chips = [app.Five app.Ten app.Twentyfive app.Hundo];
            for k = 1:length(chips)
                chips(k).Enable = state;
            end
        end

        function setActionButtonsEnabled(app, state)
            app.HIT.Enable = state;
            app.STAND.Enable = state;
            app.DoubleDown.Enable = state;
            app.Split.Enable = state;
        end

        function eligible = canReloadBankroll(app)
            % Reload is available between rounds when bankroll is below the
            % smallest chip ($5) and no wager is currently on the table.
            eligible = ~app.roundActive && ...
                app.PlayerMoney.Value < app.minBet && ...
                app.BetAmount <= 0;
        end

        function updateReloadButton(app)
            if app.canReloadBankroll()
                app.ReloadBankroll.Visible = 'on';
                app.ReloadBankroll.Enable = 'on';
            else
                app.ReloadBankroll.Visible = 'off';
                app.ReloadBankroll.Enable = 'off';
            end
        end

        function updateSplitLabels(app)
            % Update split hand total labels and highlight the active hand.
            activeColor = [1.0 0.9098 0.3922];
            inactiveColor = [0.95 0.95 0.95];

            if app.activeHand == 1
                app.SplitHand1Label.Text = sprintf('> HAND 1: %d', app.sTotals(1));
                app.SplitHand2Label.Text = sprintf('HAND 2: %d', app.sTotals(2));
                app.SplitHand1Label.FontColor = activeColor;
                app.SplitHand2Label.FontColor = inactiveColor;
            else
                app.SplitHand1Label.Text = sprintf('HAND 1: %d', app.sTotals(1));
                app.SplitHand2Label.Text = sprintf('> HAND 2: %d', app.sTotals(2));
                app.SplitHand1Label.FontColor = inactiveColor;
                app.SplitHand2Label.FontColor = activeColor;
            end

            app.PlayerTotal.Value = app.sTotals(app.activeHand);
        end

        function placeBet(app, amount)
            % Shared chip-click betting handler.
            if app.isBusy || app.roundActive
                return;
            end

            if app.PlayerMoney.Value >= amount
                app.Message.Visible = 'off';
                app.PlayerMoney.Value = app.PlayerMoney.Value - amount;
                app.BetAmount = app.BetAmount + amount;
                app.CurrentBet.Value = app.BetAmount;
                app.ClearBet.Enable = 'on';
                app.updateReloadButton();
            else
                app.showTimedMessage('Not enough money!', 28, 1.5);
            end
        end

        function endRound(app)
            % Cleanly restore controls after a round finishes.
            app.BetAmount = 0;
            app.sBet = [0 0];
            app.playingHands = 1;
            app.CurrentBet.Value = 0;
            app.roundActive = false;
            app.isBusy = false;

            app.setActionButtonsEnabled('off');
            app.Split.Visible = 'off';
            app.ClearBet.Enable = 'off';
            app.setChipsEnabled('on');
            app.ThemesDropDown.Enable = 'on';
            app.Deal.Enable = 'on';
            app.updateReloadButton();
        end

        function playDealer(app) % (IC)
            % Reveal dealer hole card, hit on soft 17 or below, and settle bets.
            app.isBusy = true;
            app.setActionButtonsEnabled('off');
            app.Split.Visible = 'off';

            % Reveal dealer face-down card and adjust starting Aces (A+A = 22 -> 12)
            app.revealDealerHoleCard();

            app.wait(0.5);
            if ~isvalid(app) || ~isvalid(app.UIFigure)
                return;
            end

            % Dealer hits on soft 17 or below until reaching hard 17+ or bust
            while app.dealerHandTotal < 17 || ...
                    (app.dealerHandTotal == 17 && app.dealerAces >= 1)

                cardIdx = app.drawCard();
                cardFile = app.cards{cardIdx, 1};
                cardVal = app.cards{cardIdx, 2};

                newImg = app.createCardImage(cardFile);
                app.dealerHitImgs(end + 1) = newImg;
                app.layoutSingleRowFan(app.dealerHitImgs, 550);

                app.dealerHandTotal = app.dealerHandTotal + cardVal;
                if cardVal == 11
                    app.dealerAces = app.dealerAces + 1;
                end

                [app.dealerHandTotal, app.dealerAces] = ...
                    app.adjustForAces(app.dealerHandTotal, app.dealerAces);
                app.DealerTotal.Value = app.dealerHandTotal;

                app.wait(0.65);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
            end

            % Settle single hand or split hands
            if app.playingHands == 1
                betTxt = app.formatDollars(app.BetAmount);
                if app.dealerHandTotal > 21
                    app.showMessage(sprintf('Dealer Busts - You Win! (+%s)', betTxt), 30);
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount * 2;
                elseif app.handTotal > app.dealerHandTotal
                    app.showMessage(sprintf('You Win! (+%s)', betTxt), 34);
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount * 2;
                elseif app.dealerHandTotal > app.handTotal
                    app.showMessage(sprintf('Dealer Wins! (-%s)', betTxt), 34);
                else
                    app.showMessage(sprintf('Push (%s returned)', betTxt), 32);
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount;
                end
            else
                results = strings(1, 2);
                for hand = 1:2
                    betTxt = app.formatDollars(app.sBet(hand));
                    if app.sBust(hand)
                        results(hand) = sprintf('Hand %d: Bust (-%s)', hand, betTxt);
                    elseif app.dealerHandTotal > 21 || app.sTotals(hand) > app.dealerHandTotal
                        results(hand) = sprintf('Hand %d: Win (+%s)', hand, betTxt);
                        app.PlayerMoney.Value = app.PlayerMoney.Value + app.sBet(hand) * 2;
                    elseif app.dealerHandTotal > app.sTotals(hand)
                        results(hand) = sprintf('Hand %d: Lose (-%s)', hand, betTxt);
                    else
                        results(hand) = sprintf('Hand %d: Push', hand);
                        app.PlayerMoney.Value = app.PlayerMoney.Value + app.sBet(hand);
                    end
                end
                app.showMessage(strjoin(results, '  |  '), 22);
            end

            app.endRound();
        end

        function advanceSplitHand(app)
            % Move from Split Hand 1 to Split Hand 2, or proceed to Dealer turn.
            if app.activeHand == 1
                app.activeHand = 2;
                app.updateSplitLabels();

                % If Hand 2 already started with 21 from the split deal
                if app.sTotals(2) == 21
                    app.showMessage('Hand 2 has 21!', 32);
                    app.wait(0.8);
                    if ~isvalid(app) || ~isvalid(app.UIFigure)
                        return;
                    end
                    app.Message.Visible = 'off';
                    app.playDealer();
                    return;
                end

                app.showMessage('Playing Hand 2', 30);
                app.wait(0.75);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
                app.Message.Visible = 'off';

                app.HIT.Enable = 'on';
                app.STAND.Enable = 'on';
                if app.PlayerMoney.Value >= app.sBet(2)
                    app.DoubleDown.Enable = 'on';
                else
                    app.DoubleDown.Enable = 'off';
                end
                app.isBusy = false;
            else
                app.setActionButtonsEnabled('off');

                % If both hands busted, reveal hole card without drawing
                if app.sBust(1) && app.sBust(2)
                    app.revealDealerHoleCard();
                    lostTxt = app.formatDollars(sum(app.sBet));
                    app.showMessage(sprintf('Both Hands Bust! (-%s)', lostTxt), 32);
                    app.endRound();
                else
                    app.playDealer();
                end
            end
        end

        function applyTheme(app, selectedTheme)
            % Apply felt, card backs, chips, and HUD colors for the chosen theme.
            switch selectedTheme
                case 'Red Hawk'
                    themeColor = [0.68 0.08 0.08];
                    feltFile = 'red-felt.jpg';
                    cardBackFile = 'black-back.png';
                    chipFolder = 'red-hawk';
                case 'Sky River'
                    themeColor = [0.11 0.56 0.78];
                    feltFile = 'baby-blue-felt.jpg';
                    cardBackFile = 'blue-back.png';
                    chipFolder = 'sky-river';
                otherwise % 'Thunder Valley'
                    themeColor = [0.1059 0.4510 0.0824];
                    feltFile = 'green-felt.jpg';
                    cardBackFile = 'classic-back.png';
                    chipFolder = 'thunder-valley';
            end

            app.CurrentThemeColor = themeColor;
            app.CurrentCardBack = app.assetPath('card-backs', cardBackFile);

            % Update HUD background colors to blend with felt
            hudControls = {app.Label, app.PlayerMoney, app.BetLabel, ...
                app.CurrentBet, app.PlayerTotal, app.DealerTotal, ...
                app.SplitHand1Label, app.SplitHand2Label};
            for k = 1:length(hudControls)
                hudControls{k}.BackgroundColor = themeColor;
            end

            % Update table felt & chips
            app.Background.ImageSource = app.assetPath('felts', feltFile);
            app.Five.ImageSource = app.assetPath('chips', chipFolder, 'chip-5.png');
            app.Ten.ImageSource = app.assetPath('chips', chipFolder, 'chip-10.png');
            app.Twentyfive.ImageSource = app.assetPath('chips', chipFolder, 'chip-25.png');
            app.Hundo.ImageSource = app.assetPath('chips', chipFolder, 'chip-100.png');

            % Reset card table cleanly between rounds
            app.hideExtraCards();
            app.SplitHand1Label.Visible = 'off';
            app.SplitHand2Label.Visible = 'off';
            app.PlayerLabel.Visible = 'off';
            app.PlayerTotal.Visible = 'off';
            app.DealerLabel.Visible = 'off';
            app.DealerTotal.Visible = 'off';
            app.Message.Visible = 'off';

            app.Card1.Visible = 'on';
            app.Card2.Visible = 'on';
            app.Card1.ImageSource = app.CurrentCardBack;
            app.Card2.ImageSource = app.CurrentCardBack;
            app.Dcard1.ImageSource = app.CurrentCardBack;
            app.Dcard2.ImageSource = app.CurrentCardBack;
        end
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: Deal
        function DealButtonPushed(app, ~)
            if app.isBusy
                return;
            end

            if app.BetAmount <= 0
                app.showTimedMessage('Place a bet first!', 28, 1.5);
                return;
            end

            app.isBusy = true;
            app.roundActive = true;

            % Lock controls immediately before any animation or pause
            app.Deal.Enable = 'off';
            app.ClearBet.Enable = 'off';
            app.ReloadBankroll.Visible = 'off';
            app.ReloadBankroll.Enable = 'off';
            app.ThemesDropDown.Enable = 'off';
            app.setChipsEnabled('off');
            app.setActionButtonsEnabled('off');
            app.Split.Visible = 'off';
            app.Message.Visible = 'off';

            % Clear previous round's cards and totals at the start of every deal
            app.hideExtraCards();
            app.PlayerLabel.Visible = 'off';
            app.PlayerTotal.Visible = 'off';
            app.DealerLabel.Visible = 'off';
            app.DealerTotal.Visible = 'off';
            app.SplitHand1Label.Visible = 'off';
            app.SplitHand2Label.Visible = 'off';
            app.Card1.Visible = 'on';
            app.Card2.Visible = 'on';
            app.Card1.ImageSource = app.CurrentCardBack;
            app.Card2.ImageSource = app.CurrentCardBack;
            app.Dcard1.ImageSource = app.CurrentCardBack;
            app.Dcard2.ImageSource = app.CurrentCardBack;

            % Reset round variables
            app.playingHands = 1;
            app.activeHand = 1;
            app.handTotal = 0;
            app.aces = 0;
            app.dealerHandTotal = 0;
            app.dealerAces = 0;
            app.dealerHoleCardIdx = 0;
            app.sTotals = [0 0];
            app.sAces = [0 0];
            app.sBet = [0 0];
            app.sBust = [false false];
            app.startingCardFiles = {'', ''};
            app.startingCardValues = [0 0];

            % Ensure at least 22 cards remain so no round ever spans two shuffles
            if ~app.deckInitialized
                app.shuffleDeck();
            elseif app.remainingCards() < app.minRoundReserve
                app.showMessage('Shuffling...', 34);
                app.shuffleDeck();
                app.wait(1.6);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
                app.Message.Visible = 'off';
            end

            % Deal first two player cards
            p1C = [app.Card1 app.Card2];
            for k = 1:2
                cardIdx = app.drawCard();
                cardFile = app.cards{cardIdx, 1};
                cardVal = app.cards{cardIdx, 2};

                p1C(k).ImageSource = app.assetPath('cards', cardFile);
                app.startingCardFiles{k} = cardFile;
                app.startingCardValues(k) = cardVal;
                app.handTotal = app.handTotal + cardVal;
                if cardVal == 11
                    app.aces = app.aces + 1;
                end
                app.wait(0.15);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
            end

            [app.handTotal, app.aces] = app.adjustForAces(app.handTotal, app.aces);
            app.PlayerLabel.Text = 'PLAYER';
            app.PlayerLabel.Visible = 'on';
            app.PlayerTotal.Value = app.handTotal;
            app.PlayerTotal.Visible = 'on';

            % Deal dealer face-up card and reserve face-down hole card
            upCardIdx = app.drawCard();
            upCardFile = app.cards{upCardIdx, 1};
            upCardVal = app.cards{upCardIdx, 2};

            app.Dcard1.ImageSource = app.assetPath('cards', upCardFile);
            app.dealerHandTotal = upCardVal;
            if upCardVal == 11
                app.dealerAces = 1;
            end

            app.dealerHoleCardIdx = app.drawCard();
            holeCardVal = app.cards{app.dealerHoleCardIdx, 2};

            app.DealerLabel.Visible = 'on';
            app.DealerTotal.Value = app.dealerHandTotal;
            app.DealerTotal.Visible = 'on';

            % Check natural Blackjack for both Player and Dealer
            dealerFullTotal = app.dealerHandTotal + holeCardVal;
            dealerFullAces = app.dealerAces + double(holeCardVal == 11);
            [dealerFullTotal, ~] = app.adjustForAces(dealerFullTotal, dealerFullAces);

            playerHasBJ = (app.handTotal == 21);
            dealerHasBJ = (dealerFullTotal == 21);

            if playerHasBJ || dealerHasBJ
                app.revealDealerHoleCard();

                if playerHasBJ && dealerHasBJ
                    app.showMessage(sprintf('Push - Both Blackjack! (%s returned)', ...
                        app.formatDollars(app.BetAmount)), 26);
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount;
                elseif playerHasBJ
                    profit = app.BetAmount * 1.5;
                    app.showMessage(sprintf('Blackjack!! (+%s)', ...
                        app.formatDollars(profit)), 36);
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount + profit;
                else
                    app.showMessage(sprintf('Dealer Blackjack! (-%s)', ...
                        app.formatDollars(app.BetAmount)), 32);
                end

                app.endRound();
                return;
            end

            % Enable gameplay controls for player's turn
            app.HIT.Enable = 'on';
            app.STAND.Enable = 'on';

            if app.PlayerMoney.Value >= app.BetAmount
                app.DoubleDown.Enable = 'on';
                if app.startingCardValues(1) == app.startingCardValues(2)
                    app.Split.Visible = 'on';
                    app.Split.Enable = 'on';
                end
            end

            app.isBusy = false;
        end

        % Button pushed function: HIT
        function HITButtonPushed(app, ~)
            if app.isBusy || ~app.roundActive
                return;
            end

            app.DoubleDown.Enable = 'off';
            app.Split.Enable = 'off';
            app.Split.Visible = 'off';

            % Normal single-hand hit (no artificial slot limit)
            if app.playingHands == 1
                cardIdx = app.drawCard();
                cardFile = app.cards{cardIdx, 1};
                cardVal = app.cards{cardIdx, 2};

                newImg = app.createCardImage(cardFile);
                app.playerHitImgs(end + 1) = newImg;
                app.layoutSingleRowFan(app.playerHitImgs, 166);

                app.handTotal = app.handTotal + cardVal;
                if cardVal == 11
                    app.aces = app.aces + 1;
                end
                [app.handTotal, app.aces] = app.adjustForAces(app.handTotal, app.aces);
                app.PlayerTotal.Value = app.handTotal;

                if app.handTotal > 21
                    app.revealDealerHoleCard();
                    app.showMessage(sprintf('BUST!! (-%s)', app.formatDollars(app.BetAmount)), 36);
                    app.endRound();
                elseif app.handTotal == 21
                    app.isBusy = true;
                    app.setActionButtonsEnabled('off');
                    app.wait(0.4);
                    if ~isvalid(app) || ~isvalid(app.UIFigure)
                        return;
                    end
                    app.playDealer();
                end
                return;
            end

            % Split-hand hit (no artificial 3-hit cap)
            hand = app.activeHand;
            cardIdx = app.drawCard();
            cardFile = app.cards{cardIdx, 1};
            cardVal = app.cards{cardIdx, 2};

            newImg = app.createCardImage(cardFile);
            if hand == 1
                app.split1CardImgs(end + 1) = newImg;
            else
                app.split2CardImgs(end + 1) = newImg;
            end
            app.layoutSplitFan(hand);

            app.sTotals(hand) = app.sTotals(hand) + cardVal;
            if cardVal == 11
                app.sAces(hand) = app.sAces(hand) + 1;
            end
            [app.sTotals(hand), app.sAces(hand)] = ...
                app.adjustForAces(app.sTotals(hand), app.sAces(hand));
            app.updateSplitLabels();

            if app.sTotals(hand) > 21
                app.sBust(hand) = true;
                app.isBusy = true;
                app.setActionButtonsEnabled('off');
                app.showMessage(sprintf('Hand %d Busts!', hand), 34);
                app.wait(0.9);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
                app.Message.Visible = 'off';
                app.advanceSplitHand();
            elseif app.sTotals(hand) == 21
                app.isBusy = true;
                app.setActionButtonsEnabled('off');
                app.wait(0.45);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
                app.advanceSplitHand();
            end
        end

        % Button pushed function: STAND
        function STANDButtonPushed(app, ~)
            if app.isBusy || ~app.roundActive
                return;
            end

            app.isBusy = true;
            app.setActionButtonsEnabled('off');
            app.Split.Visible = 'off';

            if app.playingHands == 1
                app.playDealer();
            else
                app.advanceSplitHand();
            end
        end

        % Button pushed function: Split
        function SplitButtonPushed(app, ~)
            if app.isBusy || ~app.roundActive
                return;
            end

            app.isBusy = true;
            app.setActionButtonsEnabled('off');
            app.Split.Visible = 'off';

            % Deduct matching bet for second hand
            app.PlayerMoney.Value = app.PlayerMoney.Value - app.BetAmount;
            app.playingHands = 2;
            app.activeHand = 1;
            app.sBet = [app.BetAmount app.BetAmount];
            app.CurrentBet.Value = sum(app.sBet);

            % Move original cards into dynamic split fans (Hand 1 left, Hand 2 right)
            app.Card1.Visible = 'off';
            app.Card2.Visible = 'off';
            app.PlayerLabel.Visible = 'off';
            app.PlayerTotal.Visible = 'off';

            app.split1CardImgs = app.createCardImage(app.startingCardFiles{1});
            app.split2CardImgs = app.createCardImage(app.startingCardFiles{2});
            app.layoutSplitFan(1);
            app.layoutSplitFan(2);

            app.sTotals = [app.startingCardValues(1), app.startingCardValues(2)];
            app.sAces = [double(app.startingCardValues(1) == 11), ...
                         double(app.startingCardValues(2) == 11)];

            % Deal a second card automatically to each split hand
            for hand = 1:2
                cardIdx = app.drawCard();
                cardFile = app.cards{cardIdx, 1};
                cardVal = app.cards{cardIdx, 2};

                newImg = app.createCardImage(cardFile);
                if hand == 1
                    app.split1CardImgs(end + 1) = newImg;
                else
                    app.split2CardImgs(end + 1) = newImg;
                end
                app.layoutSplitFan(hand);

                app.sTotals(hand) = app.sTotals(hand) + cardVal;
                if cardVal == 11
                    app.sAces(hand) = app.sAces(hand) + 1;
                end
                [app.sTotals(hand), app.sAces(hand)] = ...
                    app.adjustForAces(app.sTotals(hand), app.sAces(hand));
                app.wait(0.2);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
            end

            app.SplitHand1Label.Visible = 'on';
            app.SplitHand2Label.Visible = 'on';
            app.updateSplitLabels();

            if app.sTotals(1) == 21
                app.showMessage('Hand 1 has 21!', 32);
                app.wait(0.8);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
                app.Message.Visible = 'off';
                app.advanceSplitHand();
                return;
            end

            app.showMessage('Playing Hand 1', 30);
            app.wait(0.75);
            if ~isvalid(app) || ~isvalid(app.UIFigure)
                return;
            end
            app.Message.Visible = 'off';

            app.HIT.Enable = 'on';
            app.STAND.Enable = 'on';
            if app.PlayerMoney.Value >= app.sBet(1)
                app.DoubleDown.Enable = 'on';
            end

            app.isBusy = false;
        end

        % Button pushed function: DoubleDown
        function DoubleDownButtonPushed(app, ~)
            if app.isBusy || ~app.roundActive
                return;
            end

            app.isBusy = true;
            app.setActionButtonsEnabled('off');
            app.Split.Visible = 'off';

            % Normal single-hand double down
            if app.playingHands == 1
                app.PlayerMoney.Value = app.PlayerMoney.Value - app.BetAmount;
                app.BetAmount = app.BetAmount * 2;
                app.CurrentBet.Value = app.BetAmount;

                cardIdx = app.drawCard();
                cardFile = app.cards{cardIdx, 1};
                cardVal = app.cards{cardIdx, 2};

                app.DDCard.ImageSource = app.loadRotatedCardImage(cardFile);
                app.DDCard.Visible = 'on';

                app.handTotal = app.handTotal + cardVal;
                if cardVal == 11
                    app.aces = app.aces + 1;
                end
                [app.handTotal, app.aces] = app.adjustForAces(app.handTotal, app.aces);
                app.PlayerTotal.Value = app.handTotal;

                if app.handTotal > 21
                    app.revealDealerHoleCard();
                    app.showMessage(sprintf('BUST!! (-%s)', app.formatDollars(app.BetAmount)), 36);
                    app.endRound();
                else
                    app.wait(0.6);
                    if ~isvalid(app) || ~isvalid(app.UIFigure)
                        return;
                    end
                    app.playDealer();
                end
                return;
            end

            % Split-hand double down (created dynamically so it sits above split cards)
            hand = app.activeHand;
            app.PlayerMoney.Value = app.PlayerMoney.Value - app.sBet(hand);
            app.sBet(hand) = app.sBet(hand) * 2;
            app.CurrentBet.Value = sum(app.sBet);

            cardIdx = app.drawCard();
            cardFile = app.cards{cardIdx, 1};
            cardVal = app.cards{cardIdx, 2};

            ddImg = uiimage(app.UIFigure);
            ddImg.ImageSource = app.loadRotatedCardImage(cardFile);
            if hand == 1
                ddImg.Position = app.scaledPos(316, 188, 150, 105);
            else
                ddImg.Position = app.scaledPos(696, 188, 150, 105);
            end
            ddImg.Visible = 'on';
            app.splitDoubleImgs(end + 1) = ddImg;

            app.sTotals(hand) = app.sTotals(hand) + cardVal;
            if cardVal == 11
                app.sAces(hand) = app.sAces(hand) + 1;
            end
            [app.sTotals(hand), app.sAces(hand)] = ...
                app.adjustForAces(app.sTotals(hand), app.sAces(hand));
            app.updateSplitLabels();

            if app.sTotals(hand) > 21
                app.sBust(hand) = true;
                app.showMessage(sprintf('Hand %d Busts!', hand), 34);
                app.wait(0.9);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
                app.Message.Visible = 'off';
            else
                app.wait(0.6);
                if ~isvalid(app) || ~isvalid(app.UIFigure)
                    return;
                end
            end

            app.advanceSplitHand();
        end

        % Chip clicked callbacks
        function FiveImageClicked(app, ~)
            app.placeBet(5);
        end

        function TenImageClicked(app, ~)
            app.placeBet(10);
        end

        function TwentyfiveImageClicked(app, ~)
            app.placeBet(25);
        end

        function HundoClicked(app, ~)
            app.placeBet(100);
        end

        % Button pushed function: ClearBet
        function ClearBetButtonPushed(app, ~)
            if app.isBusy || app.roundActive || app.BetAmount <= 0
                return;
            end
            app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount;
            app.BetAmount = 0;
            app.CurrentBet.Value = 0;
            app.ClearBet.Enable = 'off';
            app.updateReloadButton();
        end

        % Button pushed function: ReloadBankroll
        function ReloadBankrollButtonPushed(app, ~)
            if app.isBusy || ~app.canReloadBankroll()
                return;
            end
            app.PlayerMoney.Value = 100;
            app.updateReloadButton();
            app.showTimedMessage('Bankroll reloaded ($100)', 26, 1.5);
        end

        % Value changed function: ThemesDropDown
        function ThemesDropDownValueChanged(app, ~)
            if app.isBusy || app.roundActive
                return;
            end
            app.applyTheme(app.ThemesDropDown.Value);
        end
    end

    % Component initialization
    methods (Access = private)

        function createComponents(app)
            app.assetsDir = fullfile(fileparts(mfilename('fullpath')), '..', 'assets');
            app.CurrentCardBack = app.assetPath('card-backs', 'classic-back.png');

            % Fit the 1000x750 table cleanly within the available display
            screenSize = get(groot, 'ScreenSize');
            availW = max(640, screenSize(3) - 40);
            availH = max(480, screenSize(4) - 90);
            app.uiScale = min([1, availW / 1000, availH / 750]);

            figW = round(1000 * app.uiScale);
            figH = round(750 * app.uiScale);
            figX = max(10, round((screenSize(3) - figW) / 2));
            figY = max(25, round((screenSize(4) - figH) / 2));

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [figX figY figW figH];
            app.UIFigure.Name = 'MATLAB Blackjack';
            app.UIFigure.Resize = 'off';

            % Table background felt
            app.Background = uiimage(app.UIFigure);
            app.Background.ScaleMethod = 'fill';
            app.Background.Position = [1 1 figW figH];
            app.Background.ImageSource = app.assetPath('felts', 'green-felt.jpg');

            % --- Top-Left HUD: Themes, Bankroll, Current Bet ---
            app.ThemesDropDownLabel = uilabel(app.UIFigure);
            app.ThemesDropDownLabel.HorizontalAlignment = 'right';
            app.ThemesDropDownLabel.FontSize = app.scaledFont(13);
            app.ThemesDropDownLabel.FontWeight = 'bold';
            app.ThemesDropDownLabel.FontColor = [1 1 1];
            app.ThemesDropDownLabel.Position = app.scaledPos(24, 712, 58, 22);
            app.ThemesDropDownLabel.Text = 'Theme';

            app.ThemesDropDown = uidropdown(app.UIFigure);
            app.ThemesDropDown.Items = {'Thunder Valley', 'Red Hawk', 'Sky River'};
            app.ThemesDropDown.ValueChangedFcn = createCallbackFcn(app, @ThemesDropDownValueChanged, true);
            app.ThemesDropDown.FontSize = app.scaledFont(13);
            app.ThemesDropDown.FontWeight = 'bold';
            app.ThemesDropDown.BackgroundColor = [1 1 1];
            app.ThemesDropDown.Position = app.scaledPos(88, 712, 148, 24);
            app.ThemesDropDown.Value = 'Thunder Valley';

            app.Label = uilabel(app.UIFigure);
            app.Label.BackgroundColor = app.CurrentThemeColor;
            app.Label.HorizontalAlignment = 'right';
            app.Label.FontSize = app.scaledFont(13);
            app.Label.FontWeight = 'bold';
            app.Label.FontColor = [1 0.9098 0.3922];
            app.Label.Position = app.scaledPos(24, 666, 94, 32);
            app.Label.Text = 'BANKROLL $';

            app.PlayerMoney = uieditfield(app.UIFigure, 'numeric');
            app.PlayerMoney.Editable = 'off';
            app.PlayerMoney.HorizontalAlignment = 'center';
            app.PlayerMoney.FontSize = app.scaledFont(20);
            app.PlayerMoney.FontWeight = 'bold';
            app.PlayerMoney.FontColor = [1 0.9098 0.3922];
            app.PlayerMoney.BackgroundColor = app.CurrentThemeColor;
            app.PlayerMoney.ValueDisplayFormat = '%.2f';
            app.PlayerMoney.Position = app.scaledPos(118, 666, 118, 32);
            app.PlayerMoney.Value = 100;

            app.BetLabel = uilabel(app.UIFigure);
            app.BetLabel.BackgroundColor = app.CurrentThemeColor;
            app.BetLabel.HorizontalAlignment = 'right';
            app.BetLabel.FontSize = app.scaledFont(13);
            app.BetLabel.FontWeight = 'bold';
            app.BetLabel.FontColor = [0.95 0.95 0.95];
            app.BetLabel.Position = app.scaledPos(24, 628, 94, 30);
            app.BetLabel.Text = 'BET $';

            app.CurrentBet = uieditfield(app.UIFigure, 'numeric');
            app.CurrentBet.Editable = 'off';
            app.CurrentBet.HorizontalAlignment = 'center';
            app.CurrentBet.FontSize = app.scaledFont(18);
            app.CurrentBet.FontWeight = 'bold';
            app.CurrentBet.FontColor = [1 1 1];
            app.CurrentBet.BackgroundColor = app.CurrentThemeColor;
            app.CurrentBet.ValueDisplayFormat = '%.2f';
            app.CurrentBet.Position = app.scaledPos(118, 628, 118, 30);
            app.CurrentBet.Value = 0;

            app.ClearBet = uibutton(app.UIFigure, 'push');
            app.ClearBet.ButtonPushedFcn = createCallbackFcn(app, @ClearBetButtonPushed, true);
            app.ClearBet.FontSize = app.scaledFont(12);
            app.ClearBet.FontWeight = 'bold';
            app.ClearBet.Enable = 'off';
            app.ClearBet.Position = app.scaledPos(24, 592, 102, 26);
            app.ClearBet.Text = 'Clear Bet';

            app.ReloadBankroll = uibutton(app.UIFigure, 'push');
            app.ReloadBankroll.ButtonPushedFcn = createCallbackFcn(app, @ReloadBankrollButtonPushed, true);
            app.ReloadBankroll.FontSize = app.scaledFont(12);
            app.ReloadBankroll.FontWeight = 'bold';
            app.ReloadBankroll.Enable = 'off';
            app.ReloadBankroll.Visible = 'off';
            app.ReloadBankroll.Position = app.scaledPos(134, 592, 102, 26);
            app.ReloadBankroll.Text = 'Reload $100';

            % --- Left Chip Column (Uniformly Spaced) ---
            app.ChipsLabel = uilabel(app.UIFigure);
            app.ChipsLabel.HorizontalAlignment = 'center';
            app.ChipsLabel.FontSize = app.scaledFont(10);
            app.ChipsLabel.FontWeight = 'bold';
            app.ChipsLabel.FontColor = [0.92 0.92 0.92];
            app.ChipsLabel.Position = app.scaledPos(23, 560, 140, 20);
            app.ChipsLabel.Text = 'CLICK CHIPS TO BET';

            app.Five = uiimage(app.UIFigure);
            app.Five.ImageClickedFcn = createCallbackFcn(app, @FiveImageClicked, true);
            app.Five.Position = app.scaledPos(46, 464, 94, 94);
            app.Five.ImageSource = app.assetPath('chips', 'thunder-valley', 'chip-5.png');

            app.Ten = uiimage(app.UIFigure);
            app.Ten.ImageClickedFcn = createCallbackFcn(app, @TenImageClicked, true);
            app.Ten.Position = app.scaledPos(46, 354, 94, 94);
            app.Ten.ImageSource = app.assetPath('chips', 'thunder-valley', 'chip-10.png');

            app.Twentyfive = uiimage(app.UIFigure);
            app.Twentyfive.ImageClickedFcn = createCallbackFcn(app, @TwentyfiveImageClicked, true);
            app.Twentyfive.Position = app.scaledPos(46, 244, 94, 94);
            app.Twentyfive.ImageSource = app.assetPath('chips', 'thunder-valley', 'chip-25.png');

            app.Hundo = uiimage(app.UIFigure);
            app.Hundo.ImageClickedFcn = createCallbackFcn(app, @HundoClicked, true);
            app.Hundo.Position = app.scaledPos(46, 134, 94, 94);
            app.Hundo.ImageSource = app.assetPath('chips', 'thunder-valley', 'chip-100.png');

            % --- Dealer Cards & Score Badge (Top Center) ---
            app.Dcard1 = uiimage(app.UIFigure);
            app.Dcard1.Position = app.scaledPos(440, 550, 105, 150);
            app.Dcard1.ImageSource = app.CurrentCardBack;

            app.Dcard2 = uiimage(app.UIFigure);
            app.Dcard2.Position = app.scaledPos(555, 550, 105, 150);
            app.Dcard2.ImageSource = app.CurrentCardBack;

            app.DealerLabel = uilabel(app.UIFigure);
            app.DealerLabel.HorizontalAlignment = 'right';
            app.DealerLabel.FontSize = app.scaledFont(13);
            app.DealerLabel.FontWeight = 'bold';
            app.DealerLabel.FontColor = [1 1 1];
            app.DealerLabel.Visible = 'off';
            app.DealerLabel.Position = app.scaledPos(450, 510, 108, 28);
            app.DealerLabel.Text = 'DEALER';

            app.DealerTotal = uieditfield(app.UIFigure, 'numeric');
            app.DealerTotal.Editable = 'off';
            app.DealerTotal.HorizontalAlignment = 'center';
            app.DealerTotal.FontSize = app.scaledFont(16);
            app.DealerTotal.FontWeight = 'bold';
            app.DealerTotal.FontColor = [1 0.9098 0.3922];
            app.DealerTotal.BackgroundColor = app.CurrentThemeColor;
            app.DealerTotal.ValueDisplayFormat = '%.0f';
            app.DealerTotal.Visible = 'off';
            app.DealerTotal.Position = app.scaledPos(566, 510, 64, 28);

            % --- Center Status Message Banner (High-Contrast Dark Strip) ---
            app.Message = uilabel(app.UIFigure);
            app.Message.HorizontalAlignment = 'center';
            app.Message.FontSize = app.scaledFont(34);
            app.Message.FontWeight = 'bold';
            app.Message.FontColor = [1 0.9098 0.3922];
            app.Message.BackgroundColor = [0.06 0.11 0.14];
            app.Message.Visible = 'off';
            app.Message.Position = app.scaledPos(210, 404, 680, 58);
            app.Message.Text = '';

            % --- Player Single-Hand Cards & Score Badge ---
            app.PlayerLabel = uilabel(app.UIFigure);
            app.PlayerLabel.HorizontalAlignment = 'right';
            app.PlayerLabel.FontSize = app.scaledFont(13);
            app.PlayerLabel.FontWeight = 'bold';
            app.PlayerLabel.FontColor = [1 1 1];
            app.PlayerLabel.Visible = 'off';
            app.PlayerLabel.Position = app.scaledPos(450, 326, 108, 28);
            app.PlayerLabel.Text = 'PLAYER';

            app.PlayerTotal = uieditfield(app.UIFigure, 'numeric');
            app.PlayerTotal.Editable = 'off';
            app.PlayerTotal.HorizontalAlignment = 'center';
            app.PlayerTotal.FontSize = app.scaledFont(16);
            app.PlayerTotal.FontWeight = 'bold';
            app.PlayerTotal.FontColor = [1 0.9098 0.3922];
            app.PlayerTotal.BackgroundColor = app.CurrentThemeColor;
            app.PlayerTotal.ValueDisplayFormat = '%.0f';
            app.PlayerTotal.Visible = 'off';
            app.PlayerTotal.Position = app.scaledPos(566, 326, 64, 28);

            app.Card1 = uiimage(app.UIFigure);
            app.Card1.Position = app.scaledPos(440, 166, 105, 150);
            app.Card1.ImageSource = app.CurrentCardBack;

            app.Card2 = uiimage(app.UIFigure);
            app.Card2.Position = app.scaledPos(555, 166, 105, 150);
            app.Card2.ImageSource = app.CurrentCardBack;

            app.DDCard = uiimage(app.UIFigure);
            app.DDCard.Visible = 'off';
            app.DDCard.Position = app.scaledPos(672, 188, 150, 105);

            % --- Split Hand Score Badges (Hand 1 Left, Hand 2 Right) ---
            app.SplitHand1Label = uilabel(app.UIFigure);
            app.SplitHand1Label.HorizontalAlignment = 'center';
            app.SplitHand1Label.FontSize = app.scaledFont(14);
            app.SplitHand1Label.FontWeight = 'bold';
            app.SplitHand1Label.FontColor = [1 0.9098 0.3922];
            app.SplitHand1Label.BackgroundColor = app.CurrentThemeColor;
            app.SplitHand1Label.Visible = 'off';
            app.SplitHand1Label.Position = app.scaledPos(210, 326, 160, 28);
            app.SplitHand1Label.Text = 'HAND 1: 0';

            app.SplitHand2Label = uilabel(app.UIFigure);
            app.SplitHand2Label.HorizontalAlignment = 'center';
            app.SplitHand2Label.FontSize = app.scaledFont(14);
            app.SplitHand2Label.FontWeight = 'bold';
            app.SplitHand2Label.FontColor = [0.95 0.95 0.95];
            app.SplitHand2Label.BackgroundColor = app.CurrentThemeColor;
            app.SplitHand2Label.Visible = 'off';
            app.SplitHand2Label.Position = app.scaledPos(590, 326, 160, 28);
            app.SplitHand2Label.Text = 'HAND 2: 0';

            % --- Bottom Centered Action Controls ---
            app.Deal = uibutton(app.UIFigure, 'push');
            app.Deal.ButtonPushedFcn = createCallbackFcn(app, @DealButtonPushed, true);
            app.Deal.FontSize = app.scaledFont(15);
            app.Deal.FontWeight = 'bold';
            app.Deal.Position = app.scaledPos(475, 92, 150, 34);
            app.Deal.Text = 'Deal';

            app.HIT = uibutton(app.UIFigure, 'push');
            app.HIT.ButtonPushedFcn = createCallbackFcn(app, @HITButtonPushed, true);
            app.HIT.FontSize = app.scaledFont(14);
            app.HIT.FontWeight = 'bold';
            app.HIT.Enable = 'off';
            app.HIT.Position = app.scaledPos(349, 42, 120, 32);
            app.HIT.Text = 'HIT';

            app.STAND = uibutton(app.UIFigure, 'push');
            app.STAND.ButtonPushedFcn = createCallbackFcn(app, @STANDButtonPushed, true);
            app.STAND.FontSize = app.scaledFont(14);
            app.STAND.FontWeight = 'bold';
            app.STAND.Enable = 'off';
            app.STAND.Position = app.scaledPos(485, 42, 120, 32);
            app.STAND.Text = 'STAND';

            app.DoubleDown = uibutton(app.UIFigure, 'push');
            app.DoubleDown.ButtonPushedFcn = createCallbackFcn(app, @DoubleDownButtonPushed, true);
            app.DoubleDown.FontSize = app.scaledFont(14);
            app.DoubleDown.FontWeight = 'bold';
            app.DoubleDown.Enable = 'off';
            app.DoubleDown.Position = app.scaledPos(621, 42, 130, 32);
            app.DoubleDown.Text = 'Double Down';

            app.Split = uibutton(app.UIFigure, 'push');
            app.Split.ButtonPushedFcn = createCallbackFcn(app, @SplitButtonPushed, true);
            app.Split.FontSize = app.scaledFont(14);
            app.Split.FontWeight = 'bold';
            app.Split.Enable = 'off';
            app.Split.Visible = 'off';
            app.Split.Position = app.scaledPos(767, 42, 112, 32);
            app.Split.Text = 'Split';

            % Show figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        function app = BlackjackApp(fixedDeck, fastMode)
            if nargin >= 1 && ~isempty(fixedDeck)
                app.deckOrder = app.parseFixedDeck(fixedDeck);
                app.nextCardIndex = 1;
                app.deckInitialized = true;
                app.useFixedDeck = true;
            end
            if nargin >= 2 && ~isempty(fastMode)
                app.fastMode = logical(fastMode);
            end

            createComponents(app)
            registerApp(app, app.UIFigure)

            if nargout == 0
                clear app
            end
        end

        function delete(app)
            if isvalid(app.UIFigure)
                delete(app.UIFigure)
            end
        end
    end
end
