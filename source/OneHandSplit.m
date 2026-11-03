classdef OneHandSplit < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure             matlab.ui.Figure
        ThemesDropDown       matlab.ui.control.DropDown
        ThemesDropDownLabel  matlab.ui.control.Label
        SHit2_3              matlab.ui.control.Image
        SHit2_2              matlab.ui.control.Image
        SHit2                matlab.ui.control.Image
        DDCard_Split2        matlab.ui.control.Image
        DDCard_Split1        matlab.ui.control.Image
        SHit1_3              matlab.ui.control.Image
        SHit1_2              matlab.ui.control.Image
        SHit1                matlab.ui.control.Image
        Split1               matlab.ui.control.Image
        Split2               matlab.ui.control.Image
        DDCard               matlab.ui.control.Image
        Hundo                matlab.ui.control.Image
        Twentyfive           matlab.ui.control.Image
        Five                 matlab.ui.control.Image
        Ten                  matlab.ui.control.Image
        PlayerMoney          matlab.ui.control.NumericEditField
        Label                matlab.ui.control.Label
        Split                matlab.ui.control.Button
        DoubleDown           matlab.ui.control.Button
        EditFieldLabel_2     matlab.ui.control.Label
        DHit7                matlab.ui.control.Image
        DHit6                matlab.ui.control.Image
        DHit5                matlab.ui.control.Image
        DHit4                matlab.ui.control.Image
        DHit3                matlab.ui.control.Image
        DHit2                matlab.ui.control.Image
        DHit1                matlab.ui.control.Image
        DealerTotal          matlab.ui.control.NumericEditField
        Dcard2               matlab.ui.control.Image
        Dcard1               matlab.ui.control.Image
        Message              matlab.ui.control.Label
        Hit7                 matlab.ui.control.Image
        Hit6                 matlab.ui.control.Image
        Hit5                 matlab.ui.control.Image
        Hit4                 matlab.ui.control.Image
        Hit3                 matlab.ui.control.Image
        Hit2                 matlab.ui.control.Image
        Hit1                 matlab.ui.control.Image
        HIT                  matlab.ui.control.Button
        PlayerTotal          matlab.ui.control.NumericEditField
        EditFieldLabel       matlab.ui.control.Label
        Card2                matlab.ui.control.Image
        Card1                matlab.ui.control.Image
        STAND                matlab.ui.control.Button
        Deal                 matlab.ui.control.Button
        Background           matlab.ui.control.Image
    end


    properties (Access = private)
        % All 52 cards in deck
        cards = {"C2.png", 2; "C3.png", 3; ...
            "C4.png", 4; "C5.png", 5; "C6.png", 6; ...
            "C7.png", 7; "C8.png", 8; "C9.png", 9; ...
            "C10.png", 10; "CJ.png", 10; "CQ.png", 10; ...
            "CK.png", 10; "CA.png", 11; ...
            "D2.png", 2; "D3.png", 3; ...
            "D4.png", 4; "D5.png", 5; "D6.png", 6; ...
            "D7.png", 7; "D8.png", 8; "D9.png", 9; ...
            "D10.png", 10; "DJ.png", 10; "DQ.png", 10; ...
            "DK.png", 10; "DA.png", 11; ...
            "H2.png", 2; "H3.png", 3; ...
            "H4.png", 4; "H5.png", 5; "H6.png", 6; ...
            "H7.png", 7; "H8.png", 8; "H9.png", 9; ...
            "H10.png", 10; "HJ.png", 10; "HQ.png", 10; ...
            "HK.png", 10; "HA.png", 11; ...
            "S2.png", 2; "S3.png", 3; ...
            "S4.png", 4; "S5.png", 5; "S6.png", 6; ...
            "S7.png", 7; "S8.png", 8; "S9.png", 9; ...
            "S10.png", 10; "SJ.png", 10; "SQ.png", 10; ...
            "SK.png", 10; "SA.png", 11};

        shufCards = zeros(1, 52);  % vector to shuffle 52 cards
        n = 0;                     % current # of card in deck
        handTotal = 0;             % total value of cards in hand
        aces = 0;                  % keeps the ace count
        hitNumber = 0;             % keeps count of hit cards
        CurrentCardBack = 'CardBack.png'

        % Dealer Additions
        dealerHandTotal = 0;       % total value of dealer hand
        dealerAces = 0;            % keeps dealer ace count
        dealerHitNumber = 0;       % keeps count of dealer hit cards

        % Betting System
        BetAmount = 0;
        playingHands = 1;          % 1 = normal hand, 2 = split hands

        % Split System
        activeHand = 1;                    % 1 = split hand 1, 2 = split hand 2
        sTotals = [0 0];               % split hand 1 and 2
        sAces = [0 0];                 % ace counts for split hand 1 and 2
        sHitNum = [0 0];            % hit counts for split hand 1 and 2
        sBet = [0 0];                  % bet for split hand 1 and 2
        sDone = [false false];         % checks if each split hand is finished
        sBust = [false false];         % checks if each split hand busted
        sDoubledDown = [false false];      % checks if each split hand doubled down

        % Stores the first two player cards so split can use them later
        startingCardFiles = {'', ''};
        startingCardValues = [0 0];
    end

    methods (Access = private)

        function playDealer(app) %(IC)

            p2H = [app.DHit1 app.DHit2 app.DHit3 app.DHit4 app.DHit5 app.DHit6 app.DHit7];
            pBA = [app.Five app.Ten app.Twentyfive app.Hundo];

            % Reveal dealer face down card
            app.n = app.n + 1;
            app.Dcard2.ImageSource = app.cards{app.shufCards(app.n), 1};
            app.dealerHandTotal = app.dealerHandTotal + app.cards{app.shufCards(app.n), 2};

            if app.cards{app.shufCards(app.n), 2} == 11
                app.dealerAces = app.dealerAces + 1;
            end

            % Dealer hits on soft 17 or below
            while app.dealerHandTotal < 17 || (app.dealerHandTotal == 17 && app.dealerAces >= 1)

                app.n = app.n + 1;
                app.dealerHitNumber = app.dealerHitNumber + 1;

                p2H(app.dealerHitNumber).ImageSource = app.cards{app.shufCards(app.n), 1};
                p2H(app.dealerHitNumber).Visible = 'on';
                pause(0.75);

                app.dealerHandTotal = app.dealerHandTotal + app.cards{app.shufCards(app.n), 2};

                if app.cards{app.shufCards(app.n), 2} == 11
                    app.dealerAces = app.dealerAces + 1;
                end

                if (app.dealerHandTotal > 21) && (app.dealerAces > 0)
                    app.dealerHandTotal = app.dealerHandTotal - 10;
                    app.dealerAces = app.dealerAces - 1;
                end

            end

            % Update dealer display
            app.DealerTotal.Visible = 'off';
            app.DealerTotal.Value = app.dealerHandTotal;

            % Disable player buttons
            app.HIT.Enable = 'off';
            app.STAND.Enable = 'off';
            app.DoubleDown.Enable = 'off';
            app.Message.Visible = 'on';

            %If no split occurs
            if app.playingHands == 1

                if app.dealerHandTotal > 21
                    app.Message.FontSize = 48;
                    app.Message.Text = 'You Win!';
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount * 2;

                elseif app.PlayerTotal.Value > app.dealerHandTotal
                    app.Message.FontSize = 48;
                    app.Message.Text = 'You Win!';
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount * 2;

                elseif app.dealerHandTotal > app.PlayerTotal.Value
                    app.Message.FontSize = 48;
                    app.Message.Text = 'Dealer Wins!';

                else
                    app.Message.FontSize = 48;
                    app.Message.Text = 'Push!';
                    app.PlayerMoney.Value = app.PlayerMoney.Value + app.BetAmount;
                end

                app.BetAmount = 0;

            else    %If a split does occur

                resultText = "";

                for hand = 1:2

                    if app.sBust(hand)
                        resultText = resultText + "Hand " + hand + ": Bust   ";

                    elseif app.dealerHandTotal > 21
                        resultText = resultText + "Hand " + hand + ": Win   ";
                        app.PlayerMoney.Value = app.PlayerMoney.Value + app.sBet(hand) * 2;

                    elseif app.sTotals(hand) > app.dealerHandTotal
                        resultText = resultText + "Hand " + hand + ": Win   ";
                        app.PlayerMoney.Value = app.PlayerMoney.Value + app.sBet(hand) * 2;

                    elseif app.dealerHandTotal > app.sTotals(hand)
                        resultText = resultText + "Hand " + hand + ": Lose   ";

                    else
                        resultText = resultText + "Hand " + hand + ": Push   ";
                        app.PlayerMoney.Value = app.PlayerMoney.Value + app.sBet(hand);
                    end

                end

                app.Message.FontSize = 18;
                app.Message.Text = resultText;

                app.BetAmount = 0;
                app.sBet = [0 0];

            end

            % Turn betting back on
            for a = 1:4
                pBA(a).Enable = 'on';
            end

            app.Deal.Enable = 'on';

        end

        function Hand1to2(app, event)   %hand 1 to hand 2

            if app.activeHand == 1

                app.activeHand = 2;
                app.PlayerTotal.Value = app.sTotals(2);

                app.Message.Visible = 'on';
                app.Message.FontSize = 28;
                app.Message.Text = 'Playing Hand 2';
                pause(1);
                app.Message.Visible = 'off';

                app.HIT.Enable = 'on';
                app.STAND.Enable = 'on';

                if app.PlayerMoney.Value >= app.sBet(2)
                    app.DoubleDown.Enable = 'on';
                else
                    app.DoubleDown.Enable = 'off';
                end
            else
                app.HIT.Enable = 'off';
                app.STAND.Enable = 'off';
                app.DoubleDown.Enable = 'off';

                % If both hands busted, dealer does not need to play
                if app.sBust(1) && app.sBust(2)
                    app.Message.Visible = 'on';
                    app.Message.FontSize = 42;
                    app.Message.Text = 'Both Hands Bust!';
                    app.Deal.Enable = 'on';
                    app.ThemesDropDown.Enable = 'on';

                    pBA = [app.Five app.Ten app.Twentyfive app.Hundo];

                    for a = 1:4
                        pBA(a).Enable = 'on';
                    end

                    app.BetAmount = 0;
                    app.sBet = [0 0];

                else
                    app.playDealer();
                end
            end

        end

    end


    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: Deal
        function DealButtonPushed(app, event)
            p1C = [app.Card1 app.Card2];    % player cards
            p1H = [app.Hit1 app.Hit2 app.Hit3 app.Hit4 app.Hit5 app.Hit6 app.Hit7];
            pBA = [app.Five app.Ten app.Twentyfive app.Hundo];

            % Hide normal hit cards
            for a = 1:7
                p1H(a).Visible = 'off';
            end

            % Hide normal double down card
            app.DDCard.Visible = 'off';

            %Hide drop down menu 
            app.ThemesDropDown.Enable = 'off';

            % Hide split cards
            pSC = [app.Split1 app.Split2 app.SHit1 app.SHit1_2 app.SHit1_3 ...
                app.SHit2 app.SHit2_2 app.SHit2_3 ...
                app.DDCard_Split1 app.DDCard_Split2];

            for a = 1:length(pSC)
                pSC(a).Visible = 'off';
            end

            % Show normal cards again
            app.Card1.Visible = 'on';
            app.Card2.Visible = 'on';

            % Reset split variables
            app.playingHands = 1;
            app.activeHand = 1;
            app.sTotals = [0 0];
            app.sAces = [0 0];
            app.sHitNum = [0 0];
            app.sBet = [0 0];
            app.sDone = [false false];
            app.sBust = [false false];
            app.sDoubledDown = [false false];
            app.startingCardFiles = {'', ''};
            app.startingCardValues = [0 0];

            % Shuffle when deck goes below 35
            if app.n >= 35

                for a = 1:2
                    p1C(a).ImageSource = app.CurrentCardBack;
                end

                app.PlayerTotal.Value = 0;
                app.ThemesDropDown.Enable = 'off';
                app.Deal.Enable = 'off';
                app.HIT.Enable = 'off';
                app.STAND.Enable = 'off';
                app.DoubleDown.Enable = 'off';
                app.Split.Enable = 'off';
                app.Split.Visible = 'off';
                app.Dcard1.ImageSource = app.CurrentCardBack;
                app.Dcard2.ImageSource = app.CurrentCardBack;
                app.DHit1.Visible = 'off';
                app.DHit2.Visible = 'off';
                app.DHit3.Visible = 'off';
                app.DHit4.Visible = 'off';
                app.DHit5.Visible = 'off';
                app.DHit6.Visible = 'off';
                app.DHit7.Visible = 'off';

                app.Message.Visible = 'on';
                app.Message.Text = 'Shuffling';

                app.n = 0;
                pause(3);

            end

            % Enable/disable buttons after deal starts
            app.Deal.Enable = 'off';
            app.HIT.Enable = 'on';
            app.STAND.Enable = 'on';
            app.Message.Visible = 'off';
            app.DoubleDown.Enable = 'off';
            app.Split.Enable = 'off';
            app.Split.Visible = 'off';

            % Bets are off
            for a = 1:4
                pBA(a).Enable = 'off';
            end

            % Reset player hand
            app.PlayerTotal.Value = 0;
            app.aces = 0;
            app.hitNumber = 0;

            % Shuffle new deck if needed
            if app.n == 0
                rng('shuffle');
                app.shufCards = randperm(52);
                %app.shufCards = [13 13 13 13 randperm(48)];
            end

            % Deals first and second player card
            for a = 1:length(p1C)
                app.n = app.n + 1;
                p1C(a).ImageSource = app.cards{app.shufCards(app.n), 1};
                app.startingCardFiles{a} = app.cards{app.shufCards(app.n), 1};
                app.startingCardValues(a) = app.cards{app.shufCards(app.n), 2};
                app.PlayerTotal.Value = app.PlayerTotal.Value + ...
                    app.cards{app.shufCards(app.n), 2};
                pause(0.1);
                if app.cards{app.shufCards(app.n), 2} == 11
                    app.aces = app.aces + 1;
                end
            end

            % Adjust for aces
            if app.PlayerTotal.Value > 21 && app.aces >= 1
                app.aces = app.aces - 1;
                app.PlayerTotal.Value = app.PlayerTotal.Value - 10;
            end

            % Check if split is possible
            if app.startingCardValues(1) == app.startingCardValues(2) && ...
                    app.PlayerMoney.Value >= app.BetAmount && app.BetAmount > 0
                app.Split.Visible = 'on';
                app.Split.Enable = 'on';
            end
            % Reset dealer for new round
            p2H = [app.DHit1 app.DHit2 app.DHit3 app.DHit4 app.DHit5 app.DHit6 app.DHit7];
            for a = 1:7
                p2H(a).Visible = 'off';
            end

            app.dealerHandTotal = 0;
            app.dealerAces = 0;
            app.dealerHitNumber = 0;

            app.DealerTotal.Value = 0;
            app.DealerTotal.Visible = 'off';
            app.Dcard2.ImageSource = app.CurrentCardBack;

            % Deal dealer face up card
            app.n = app.n + 1;

            p2C = [app.Dcard1 app.Dcard2];
            p2C(1).ImageSource = app.cards{app.shufCards(app.n), 1};

            app.dealerHandTotal = app.dealerHandTotal + app.cards{app.shufCards(app.n), 2};
            if app.cards{app.shufCards(app.n), 2} == 11
                app.dealerAces = app.dealerAces + 1;
            end
            % Blackjack
            if app.PlayerTotal.Value == 21

                app.Message.Visible = 'on';
                app.Message.FontSize = 48;
                app.Message.Text = 'Blackjack!!';

                app.HIT.Enable = 'off';
                app.STAND.Enable = 'off';
                app.DoubleDown.Enable = 'off';
                app.Split.Enable = 'off';
                app.Split.Visible = 'off';

                app.Deal.Enable = 'on';


                app.PlayerMoney.Value = app.PlayerMoney.Value + ...
                    (app.BetAmount * 1.5) + app.BetAmount;

                app.BetAmount = 0;

                for a = 1:4
                    pBA(a).Enable = 'on';
                end

                return;

            end

            % Double down is available if player has enough money
            if app.PlayerMoney.Value >= app.BetAmount && app.BetAmount > 0
                app.DoubleDown.Enable = 'on';
            end
        end

        % Button pushed function: HIT
        function HITButtonPushed(app, event)
            pBA = [app.Five app.Ten app.Twentyfive app.Hundo];

            app.DoubleDown.Enable = 'off';
            app.Split.Visible = 'off';
            app.Split.Enable = 'off';

            %if we don't split
            if app.playingHands == 1
                p1H = [app.Hit1 app.Hit2 app.Hit3 app.Hit4 app.Hit5 app.Hit6 app.Hit7];
                app.n = app.n + 1;
                app.hitNumber = app.hitNumber + 1;
                p1H(app.hitNumber).Visible = 'on';
                p1H(app.hitNumber).ImageSource = app.cards{app.shufCards(app.n), 1};
                app.PlayerTotal.Value = app.PlayerTotal.Value + ...
                    app.cards{app.shufCards(app.n), 2};
                if app.cards{app.shufCards(app.n), 2} == 11
                    app.aces = app.aces + 1;
                end
                if app.PlayerTotal.Value > 21 && app.aces >= 1
                    app.PlayerTotal.Value = app.PlayerTotal.Value - 10;
                    app.aces = app.aces - 1;
                end

                if app.PlayerTotal.Value > 21
                    app.Message.Visible = 'on';
                    app.Message.FontSize = 48;
                    app.Message.Text = 'BUST!!';
                    app.ThemesDropDown.Enable = 'on';
                    app.HIT.Enable = 'off';
                    app.STAND.Enable = 'off';
                    app.DoubleDown.Enable = 'off';
                    app.Deal.Enable = 'on';
                    app.BetAmount = 0;
                    for a = 1:4
                        pBA(a).Enable = 'on';
                    end
                end

                if app.hitNumber == 7
                    app.HIT.Enable = 'off';
                    app.hitNumber = 0;
                end
                return;
            end
            %if we splittin
            hand = app.activeHand;
            if hand == 1
                splitHitImgs = [app.SHit1 app.SHit1_2 app.SHit1_3];
            else
                splitHitImgs = [app.SHit2 app.SHit2_2 app.SHit2_3];
            end
            app.n = app.n + 1;
            app.sHitNum(hand) = app.sHitNum(hand) + 1;
            if app.sHitNum(hand) > length(splitHitImgs)
                app.HIT.Enable = 'off';
                return;
            end
            splitHitImgs(app.sHitNum(hand)).Visible = 'on';
            splitHitImgs(app.sHitNum(hand)).ImageSource = app.cards{app.shufCards(app.n), 1};
            app.sTotals(hand) = app.sTotals(hand) + ...
                app.cards{app.shufCards(app.n), 2};
            if app.cards{app.shufCards(app.n), 2} == 11
                app.sAces(hand) = app.sAces(hand) + 1;
            end

            if app.sTotals(hand) > 21 && app.sAces(hand) >= 1
                app.sTotals(hand) = app.sTotals(hand) - 10;
                app.sAces(hand) = app.sAces(hand) - 1;
            end
            app.PlayerTotal.Value = app.sTotals(hand);
            if app.sTotals(hand) > 21
                app.sBust(hand) = true;
                app.sDone(hand) = true;
                app.Message.Visible = 'on';
                app.Message.FontSize = 42;
                app.Message.Text = ['Hand ' num2str(hand) ' Busts!'];
                pause(1);
                app.Message.Visible = 'off';
                Hand1to2(app, event);
            end
        end

        % Button pushed function: STAND
        function STANDButtonPushed(app, event)
            %Enable drop down menu
            app.ThemesDropDown.Enable = 'on';
            app.Split.Enable = "off";
            
            %reg standing
            if app.playingHands == 1
                app.HIT.Enable = 'off';
                app.STAND.Enable = 'off';
                app.DoubleDown.Enable = 'off';
                app.playDealer();
                return;
            end
            %if we split
            app.sDone(app.activeHand) = true;
            Hand1to2(app, event);

        end

        % Button pushed function: Split
        function SplitButtonPushed(app, event)
            % Take second bet
            app.PlayerMoney.Value = app.PlayerMoney.Value - app.BetAmount;

            % Turn on split mode
            app.playingHands = 2;
            app.activeHand = 1;

            % Each split hand starts with the original bet
            app.sBet = [app.BetAmount app.BetAmount];

            % Move original two player cards into split positions
            app.Split1.ImageSource = app.startingCardFiles{1};
            app.Split2.ImageSource = app.startingCardFiles{2};

            app.Split1.Visible = 'on';
            app.Split2.Visible = 'on';

            % Hide original center player cards
            app.Card1.Visible = 'off';
            app.Card2.Visible = 'off';

            % Set totals for both split hands
            app.sTotals(1) = app.startingCardValues(1);
            app.sTotals(2) = app.startingCardValues(2);

            % Reset and set split ace counts
            app.sAces = [0 0];

            if app.startingCardValues(1) == 11
                app.sAces(1) = 1;
            end

            if app.startingCardValues(2) == 11
                app.sAces(2) = 1;
            end

            % Show active hand total
            app.PlayerTotal.Value = app.sTotals(app.activeHand);

            % Disable split after one split max
            app.Split.Enable = 'off';
            app.Split.Visible = 'off';

            % Check if double down is possible on hand 1
            if app.PlayerMoney.Value >= app.sBet(app.activeHand)
                app.DoubleDown.Enable = 'on';
            else
                app.DoubleDown.Enable = 'off';
            end
            app.Message.Visible = 'on';
            app.Message.FontSize = 28;
            app.Message.Text = 'Playing Hand 1';
            pause(1);
            app.Message.Visible = 'off';

        end

        % Button pushed function: DoubleDown
        function DoubleDownButtonPushed(app, event)
            pBA = [app.Five app.Ten app.Twentyfive app.Hundo];

            if app.playingHands == 1
                app.HIT.Enable = 'off';
                app.DoubleDown.Enable = 'off';
                app.PlayerMoney.Value = app.PlayerMoney.Value - app.BetAmount;
                app.BetAmount = app.BetAmount * 2;
                app.DDCard.Visible = 'on';
                app.n = app.n + 1;
                pathToMLAPP = fileparts(mfilename('fullpath'));
                app.DDCard.ImageSource = rot90( ...
                    imread(fullfile(pathToMLAPP, app.cards{app.shufCards(app.n), 1})), 1);
                app.PlayerTotal.Value = app.PlayerTotal.Value + ...
                    app.cards{app.shufCards(app.n), 2};
                if app.cards{app.shufCards(app.n), 2} == 11
                    app.aces = app.aces + 1;
                end
                if app.PlayerTotal.Value > 21 && app.aces >= 1
                    app.PlayerTotal.Value = app.PlayerTotal.Value - 10;
                    app.aces = app.aces - 1;
                end
                if app.PlayerTotal.Value > 21
                    app.Message.Visible = 'on';
                    app.Message.FontSize = 48;
                    app.Message.Text = 'BUST!!';
                    app. ThemesDropDown.Enable = 'on';
                    app.HIT.Enable = 'off';
                    app.STAND.Enable = 'off';
                    app.DoubleDown.Enable = 'off';
                    app.Deal.Enable = 'on';
                    for a = 1:4
                        pBA(a).Enable = 'on';
                    end
                    app.BetAmount = 0;
                else
                    pause(0.5);
                    STANDButtonPushed(app, event);
                end

                return;
            end
            %Split & Double Down
            % Take extra bet for current split hand
            app.PlayerMoney.Value = app.PlayerMoney.Value - app.sBet(app.activeHand);
            app.sBet(app.activeHand) = app.sBet(app.activeHand) * 2;
            app.sDoubledDown(app.activeHand) = true;
            app.HIT.Enable = 'off';
            app.DoubleDown.Enable = 'off';
            app.n = app.n + 1;
            pathToMLAPP = fileparts(mfilename('fullpath'));

            % Place rotated double down card on correct split hand
            if app.activeHand == 1
                app.DDCard_Split1.Visible = 'on';
                app.DDCard_Split1.ImageSource = rot90( ...
                    imread(fullfile(pathToMLAPP, app.cards{app.shufCards(app.n), 1})), 1);
            else
                app.DDCard_Split2.Visible = 'on';
                app.DDCard_Split2.ImageSource = rot90( ...
                    imread(fullfile(pathToMLAPP, app.cards{app.shufCards(app.n), 1})), 1);
            end
            app.sTotals(app.activeHand) = app.sTotals(app.activeHand) + ...
                app.cards{app.shufCards(app.n), 2};
            if app.cards{app.shufCards(app.n), 2} == 11
                app.sAces(app.activeHand) = app.sAces(app.activeHand) + 1;
            end
            if app.sTotals(app.activeHand) > 21 && app.sAces(app.activeHand) >= 1
                app.sTotals(app.activeHand) = app.sTotals(app.activeHand) - 10;
                app.sAces(app.activeHand) = app.sAces(app.activeHand) - 1;
            end
            app.PlayerTotal.Value = app.sTotals(app.activeHand);
            if app.sTotals(app.activeHand) > 21
                app.sBust(app.activeHand) = true;
                app.Message.Visible = 'on';
                app.Message.FontSize = 42;
                app.Message.Text = ['Hand ' num2str(app.activeHand) ' Busts!'];
                pause(1);
                app.Message.Visible = 'off';
            end
            app.sDone(app.activeHand) = true;
            pause(0.5);
            Hand1to2(app, event);

        end

        % Image clicked function: Five
        function FiveImageClicked(app, event)
            if app.PlayerMoney.Value >= 5
                app.PlayerMoney.Value = app.PlayerMoney.Value - 5;
                app.BetAmount = app.BetAmount + 5;
            else
                app.Message.Visible = 'on';
                app.Message.FontSize = 32;
                app.Message.Text = 'Not enough Money';
                pause(2)
                app.Message.Visible = 'off';
            end
        end

        % Image clicked function: Ten
        function TenImageClicked(app, event)
            if app.PlayerMoney.Value >= 10
                app.PlayerMoney.Value = app.PlayerMoney.Value - 10;
                app.BetAmount = app.BetAmount + 10;
            else
                app.Message.Visible = 'on';
                app.Message.FontSize = 32;
                app.Message.Text = 'Not enough Money';
                pause(2)
                app.Message.Visible = 'off';
            end
        end

        % Image clicked function: Twentyfive
        function TwentyfiveImageClicked(app, event)
            if app.PlayerMoney.Value >= 25
                app.PlayerMoney.Value = app.PlayerMoney.Value - 25;
                app.BetAmount = app.BetAmount + 25;
            else
                app.Message.Visible = 'on';
                app.Message.FontSize = 32;
                app.Message.Text = 'Not enough Money';
                pause(2)
                app.Message.Visible = 'off';
            end
        end

        % Image clicked function: Hundo
        function HundoClicked(app, event)
            if app.PlayerMoney.Value >= 100
                app.PlayerMoney.Value = app.PlayerMoney.Value - 100;
                app.BetAmount = app.BetAmount + 100;
            else
                app.Message.Visible = 'on';
                app.Message.FontSize = 32;
                app.Message.Text = 'Not enough Money';
                pause(2)
                app.Message.Visible = 'off';
            end
        end

        % Value changed function: ThemesDropDown
        function ThemesDropDownValueChanged(app, event)
            selectedTheme = app.ThemesDropDown.Value;

            extraCards = [app.Hit1 app.Hit2 app.Hit3 app.Hit4 app.Hit5 app.Hit6 app.Hit7 ...
                app.DHit1 app.DHit2 app.DHit3 app.DHit4 app.DHit5 app.DHit6 app.DHit7 ...
                app.SHit1 app.SHit1_2 app.SHit1_3 ...
                app.SHit2 app.SHit2_2 app.SHit2_3 ...
                app.DDCard app.DDCard_Split1 app.DDCard_Split2];

            for a = 1:length(extraCards)
                extraCards(a).Visible = 'off';
            end

            switch selectedTheme

                case 'Thunder Valley '
                    %felt
                    app.PlayerMoney.BackgroundColor = [.11 .45 .08];
                    app.Label.BackgroundColor = [.11 .45 .08];
                    app.Background.ImageSource = 'greenFelt.jpg';
                   
                    %player cards
                    app.CurrentCardBack = 'CardBack.png';
                    app.Card1.ImageSource = app.CurrentCardBack;
                    app.Card2.ImageSource = app.CurrentCardBack;
                    app.Split1.ImageSource = app.CurrentCardBack;
                    app.Split2.ImageSource = app.CurrentCardBack;


                    %dealer cards
                    app.Dcard2.ImageSource = app.CurrentCardBack;
                    app.Dcard1.ImageSource = app.CurrentCardBack;

                    %chips
                    app.Five.ImageSource = '5Chip.PNG';
                    app.Ten.ImageSource = '10Chip.PNG';
                    app.Twentyfive.ImageSource = '25Chip.PNG';
                    app.Hundo.ImageSource = '100Chip.PNG';

                case 'Red Hawk'
                    %felt
                    app.PlayerMoney.BackgroundColor = [1.0 0 0];
                    app.Label.BackgroundColor = [1.0 0 0];
                    app.Background.ImageSource = 'RedFelt.jpg';

                    %player cards
                    app.CurrentCardBack = 'BlackCard.png';
                    app.Card1.ImageSource = app.CurrentCardBack;
                    app.Card2.ImageSource = app.CurrentCardBack;
                    app.Split1.ImageSource = app.CurrentCardBack;
                    app.Split2.ImageSource = app.CurrentCardBack;


                    %dealer cards
                    app.Dcard2.ImageSource = app.CurrentCardBack;
                    app.Dcard1.ImageSource = app.CurrentCardBack;

                    %chips
                    app.Five.ImageSource = 'RedHawk5.PNG';
                    app.Ten.ImageSource = 'RedHawk10.PNG';
                    app.Twentyfive.ImageSource = 'RedHawk25.PNG';
                    app.Hundo.ImageSource = 'RedHawk100.PNG';

                case 'Sky River'
                    %felt
                    app.PlayerMoney.BackgroundColor = [.18 .75 .94];
                    app.Label.BackgroundColor = [.18 .75 .94];
                    app.PlayerMoney
                    app.Background.ImageSource = 'BabyBlueFelt.jpg';

                    %player cards
                    app.CurrentCardBack = 'BlueCard.png';
                    app.Card1.ImageSource = app.CurrentCardBack;
                    app.Card2.ImageSource = app.CurrentCardBack;
                    app.Split1.ImageSource = app.CurrentCardBack;
                    app.Split2.ImageSource = app.CurrentCardBack;


                    %dealer cards
                    app.Dcard2.ImageSource = app.CurrentCardBack;
                    app.Dcard1.ImageSource = app.CurrentCardBack;

                    %chips
                    app.Five.ImageSource = 'SkyRiver5.PNG';
                    app.Ten.ImageSource = 'SkyRiver10.PNG';
                    app.Twentyfive.ImageSource = 'SkyRiver25.PNG';
                    app.Hundo.ImageSource = 'SkyRiver100.PNG';

            end
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Get the file path for locating images
            pathToMLAPP = fileparts(mfilename('fullpath'));

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [50 50 1000 750];
            app.UIFigure.Name = 'MATLAB App';

            % Create Background
            app.Background = uiimage(app.UIFigure);
            app.Background.ScaleMethod = 'fill';
            app.Background.Position = [1 1 1000 750];
            app.Background.ImageSource = fullfile(pathToMLAPP, 'greenFelt.jpg');

            % Create Deal
            app.Deal = uibutton(app.UIFigure, 'push');
            app.Deal.ButtonPushedFcn = createCallbackFcn(app, @DealButtonPushed, true);
            app.Deal.FontSize = 14;
            app.Deal.FontWeight = 'bold';
            app.Deal.Position = [428 76 129 30];
            app.Deal.Text = 'Deal';

            % Create STAND
            app.STAND = uibutton(app.UIFigure, 'push');
            app.STAND.ButtonPushedFcn = createCallbackFcn(app, @STANDButtonPushed, true);
            app.STAND.FontSize = 14;
            app.STAND.FontWeight = 'bold';
            app.STAND.Enable = 'off';
            app.STAND.Position = [556 42 100 25];
            app.STAND.Text = 'STAND';

            % Create Card1
            app.Card1 = uiimage(app.UIFigure);
            app.Card1.Position = [378 113 105 150];
            app.Card1.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Card2
            app.Card2 = uiimage(app.UIFigure);
            app.Card2.Position = [502 113 105 150];
            app.Card2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create EditFieldLabel
            app.EditFieldLabel = uilabel(app.UIFigure);
            app.EditFieldLabel.HorizontalAlignment = 'right';
            app.EditFieldLabel.Enable = 'off';
            app.EditFieldLabel.Visible = 'off';
            app.EditFieldLabel.Position = [428 272 55 22];
            app.EditFieldLabel.Text = 'Edit Field';

            % Create PlayerTotal
            app.PlayerTotal = uieditfield(app.UIFigure, 'numeric');
            app.PlayerTotal.HorizontalAlignment = 'center';
            app.PlayerTotal.Enable = 'off';
            app.PlayerTotal.Visible = 'off';
            app.PlayerTotal.Position = [428 272 129 39];

            % Create HIT
            app.HIT = uibutton(app.UIFigure, 'push');
            app.HIT.ButtonPushedFcn = createCallbackFcn(app, @HITButtonPushed, true);
            app.HIT.FontSize = 14;
            app.HIT.FontWeight = 'bold';
            app.HIT.Enable = 'off';
            app.HIT.Position = [329 41 100 25];
            app.HIT.Text = 'HIT';

            % Create Hit1
            app.Hit1 = uiimage(app.UIFigure);
            app.Hit1.Visible = 'off';
            app.Hit1.Position = [556 195 105 150];
            app.Hit1.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Hit2
            app.Hit2 = uiimage(app.UIFigure);
            app.Hit2.Visible = 'off';
            app.Hit2.Position = [606 195 105 150];
            app.Hit2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Hit3
            app.Hit3 = uiimage(app.UIFigure);
            app.Hit3.Visible = 'off';
            app.Hit3.Position = [660 195 105 150];
            app.Hit3.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Hit4
            app.Hit4 = uiimage(app.UIFigure);
            app.Hit4.Visible = 'off';
            app.Hit4.Position = [708 195 105 150];
            app.Hit4.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Hit5
            app.Hit5 = uiimage(app.UIFigure);
            app.Hit5.Visible = 'off';
            app.Hit5.Position = [753 195 105 150];
            app.Hit5.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Hit6
            app.Hit6 = uiimage(app.UIFigure);
            app.Hit6.Visible = 'off';
            app.Hit6.Position = [812 195 105 150];
            app.Hit6.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Hit7
            app.Hit7 = uiimage(app.UIFigure);
            app.Hit7.Visible = 'off';
            app.Hit7.Position = [857 195 105 150];
            app.Hit7.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Message
            app.Message = uilabel(app.UIFigure);
            app.Message.HorizontalAlignment = 'center';
            app.Message.FontWeight = 'bold';
            app.Message.FontColor = [1 0.9098 0.3922];
            app.Message.Visible = 'off';
            app.Message.Position = [320 343 361 66];
            app.Message.Text = '';

            % Create Dcard1
            app.Dcard1 = uiimage(app.UIFigure);
            app.Dcard1.Position = [502 538 105 150];
            app.Dcard1.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Dcard2
            app.Dcard2 = uiimage(app.UIFigure);
            app.Dcard2.Position = [379 538 105 150];
            app.Dcard2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DealerTotal
            app.DealerTotal = uieditfield(app.UIFigure, 'numeric');
            app.DealerTotal.Editable = 'off';
            app.DealerTotal.HorizontalAlignment = 'center';
            app.DealerTotal.Enable = 'off';
            app.DealerTotal.Visible = 'off';
            app.DealerTotal.Position = [429 476 129 39];

            % Create DHit1
            app.DHit1 = uiimage(app.UIFigure);
            app.DHit1.Visible = 'off';
            app.DHit1.Position = [556 476 105 150];
            app.DHit1.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DHit2
            app.DHit2 = uiimage(app.UIFigure);
            app.DHit2.Visible = 'off';
            app.DHit2.Position = [605 476 105 150];
            app.DHit2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DHit3
            app.DHit3 = uiimage(app.UIFigure);
            app.DHit3.Visible = 'off';
            app.DHit3.Position = [650 476 105 150];
            app.DHit3.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DHit4
            app.DHit4 = uiimage(app.UIFigure);
            app.DHit4.Visible = 'off';
            app.DHit4.Position = [708 476 105 150];
            app.DHit4.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DHit5
            app.DHit5 = uiimage(app.UIFigure);
            app.DHit5.Visible = 'off';
            app.DHit5.Position = [753 476 105 150];
            app.DHit5.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DHit6
            app.DHit6 = uiimage(app.UIFigure);
            app.DHit6.Visible = 'off';
            app.DHit6.Position = [812 476 105 150];
            app.DHit6.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DHit7
            app.DHit7 = uiimage(app.UIFigure);
            app.DHit7.Visible = 'off';
            app.DHit7.Position = [857 476 105 150];
            app.DHit7.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create EditFieldLabel_2
            app.EditFieldLabel_2 = uilabel(app.UIFigure);
            app.EditFieldLabel_2.HorizontalAlignment = 'right';
            app.EditFieldLabel_2.Visible = 'off';
            app.EditFieldLabel_2.Position = [429 476 55 22];
            app.EditFieldLabel_2.Text = 'Edit Field';

            % Create DoubleDown
            app.DoubleDown = uibutton(app.UIFigure, 'push');
            app.DoubleDown.ButtonPushedFcn = createCallbackFcn(app, @DoubleDownButtonPushed, true);
            app.DoubleDown.FontSize = 14;
            app.DoubleDown.FontWeight = 'bold';
            app.DoubleDown.Enable = 'off';
            app.DoubleDown.Position = [837 42 125 25];
            app.DoubleDown.Text = 'Double Down';

            % Create Split
            app.Split = uibutton(app.UIFigure, 'push');
            app.Split.ButtonPushedFcn = createCallbackFcn(app, @SplitButtonPushed, true);
            app.Split.FontSize = 14;
            app.Split.FontWeight = 'bold';
            app.Split.Enable = 'off';
            app.Split.Visible = 'off';
            app.Split.Position = [701 42 119 25];
            app.Split.Text = 'Split';

            % Create Label
            app.Label = uilabel(app.UIFigure);
            app.Label.BackgroundColor = [0.1059 0.451 0.0824];
            app.Label.HorizontalAlignment = 'center';
            app.Label.FontSize = 18;
            app.Label.FontColor = [1 0.9098 0.3922];
            app.Label.Position = [48 676 25 32];
            app.Label.Text = '$';

            % Create PlayerMoney
            app.PlayerMoney = uieditfield(app.UIFigure, 'numeric');
            app.PlayerMoney.Editable = 'off';
            app.PlayerMoney.HorizontalAlignment = 'center';
            app.PlayerMoney.FontSize = 24;
            app.PlayerMoney.FontWeight = 'bold';
            app.PlayerMoney.FontColor = [1 0.9098 0.3922];
            app.PlayerMoney.BackgroundColor = [0.1059 0.451 0.0824];
            app.PlayerMoney.Position = [72 676 100 32];
            app.PlayerMoney.Value = 100;

            % Create Ten
            app.Ten = uiimage(app.UIFigure);
            app.Ten.ImageClickedFcn = createCallbackFcn(app, @TenImageClicked, true);
            app.Ten.Position = [49 311 100 100];
            app.Ten.ImageSource = fullfile(pathToMLAPP, '10Chip.png');

            % Create Five
            app.Five = uiimage(app.UIFigure);
            app.Five.ImageClickedFcn = createCallbackFcn(app, @FiveImageClicked, true);
            app.Five.Position = [49 410 100 100];
            app.Five.ImageSource = fullfile(pathToMLAPP, '5Chip.png');

            % Create Twentyfive
            app.Twentyfive = uiimage(app.UIFigure);
            app.Twentyfive.ImageClickedFcn = createCallbackFcn(app, @TwentyfiveImageClicked, true);
            app.Twentyfive.Position = [49 200 100 100];
            app.Twentyfive.ImageSource = fullfile(pathToMLAPP, '25Chip.png');

            % Create Hundo
            app.Hundo = uiimage(app.UIFigure);
            app.Hundo.ImageClickedFcn = createCallbackFcn(app, @HundoClicked, true);
            app.Hundo.Position = [49 96 100 100];
            app.Hundo.ImageSource = fullfile(pathToMLAPP, '100Chip.png');

            % Create DDCard
            app.DDCard = uiimage(app.UIFigure);
            app.DDCard.Visible = 'off';
            app.DDCard.HorizontalAlignment = 'right';
            app.DDCard.VerticalAlignment = 'top';
            app.DDCard.Position = [502 195 150 105];
            app.DDCard.ImageSource = fullfile(pathToMLAPP, 'DoubleDownCard.png');

            % Create Split2
            app.Split2 = uiimage(app.UIFigure);
            app.Split2.Visible = 'off';
            app.Split2.Position = [260 113 105 150];
            app.Split2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create Split1
            app.Split1 = uiimage(app.UIFigure);
            app.Split1.Visible = 'off';
            app.Split1.Position = [621 113 105 150];
            app.Split1.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create SHit1
            app.SHit1 = uiimage(app.UIFigure);
            app.SHit1.Visible = 'off';
            app.SHit1.Position = [665 194 105 150];
            app.SHit1.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create SHit1_2
            app.SHit1_2 = uiimage(app.UIFigure);
            app.SHit1_2.Visible = 'off';
            app.SHit1_2.Position = [710 194 105 150];
            app.SHit1_2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create SHit1_3
            app.SHit1_3 = uiimage(app.UIFigure);
            app.SHit1_3.Visible = 'off';
            app.SHit1_3.Position = [764 195 105 150];
            app.SHit1_3.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create DDCard_Split1
            app.DDCard_Split1 = uiimage(app.UIFigure);
            app.DDCard_Split1.Visible = 'off';
            app.DDCard_Split1.HorizontalAlignment = 'right';
            app.DDCard_Split1.VerticalAlignment = 'top';
            app.DDCard_Split1.Position = [621 189 150 105];
            app.DDCard_Split1.ImageSource = fullfile(pathToMLAPP, 'DoubleDownCard.png');

            % Create DDCard_Split2
            app.DDCard_Split2 = uiimage(app.UIFigure);
            app.DDCard_Split2.Visible = 'off';
            app.DDCard_Split2.HorizontalAlignment = 'right';
            app.DDCard_Split2.VerticalAlignment = 'top';
            app.DDCard_Split2.Position = [260 195 150 105];
            app.DDCard_Split2.ImageSource = fullfile(pathToMLAPP, 'DoubleDownCard.png');

            % Create SHit2
            app.SHit2 = uiimage(app.UIFigure);
            app.SHit2.Visible = 'off';
            app.SHit2.Position = [305 195 105 150];
            app.SHit2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create SHit2_2
            app.SHit2_2 = uiimage(app.UIFigure);
            app.SHit2_2.Visible = 'off';
            app.SHit2_2.Position = [364 195 105 150];
            app.SHit2_2.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create SHit2_3
            app.SHit2_3 = uiimage(app.UIFigure);
            app.SHit2_3.Visible = 'off';
            app.SHit2_3.Position = [409 195 105 150];
            app.SHit2_3.ImageSource = fullfile(pathToMLAPP, 'CardBack.png');

            % Create ThemesDropDownLabel
            app.ThemesDropDownLabel = uilabel(app.UIFigure);
            app.ThemesDropDownLabel.HorizontalAlignment = 'right';
            app.ThemesDropDownLabel.FontWeight = 'bold';
            app.ThemesDropDownLabel.FontColor = [1 1 1];
            app.ThemesDropDownLabel.Position = [24 718 50 22];
            app.ThemesDropDownLabel.Text = 'Themes';

            % Create ThemesDropDown
            app.ThemesDropDown = uidropdown(app.UIFigure);
            app.ThemesDropDown.Items = {'Thunder Valley ', 'Red Hawk', 'Sky River'};
            app.ThemesDropDown.ValueChangedFcn = createCallbackFcn(app, @ThemesDropDownValueChanged, true);
            app.ThemesDropDown.FontWeight = 'bold';
            app.ThemesDropDown.BackgroundColor = [1 1 1];
            app.ThemesDropDown.Position = [89 718 150 22];
            app.ThemesDropDown.Value = 'Thunder Valley ';

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = OneHandSplit

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure)
        end
    end
end