classdef tBlackjackApp < matlab.uitest.TestCase
    % tBlackjackApp Automated UI tests for BlackjackApp using deterministic decks.
    %
    % Run from the repository root with:
    %   runtests('tests/tBlackjackApp.m')

    methods (Access = private)
        function app = launchFixedApp(testCase, deckCodes)
            repoRoot = fileparts(fileparts(mfilename('fullpath')));
            addpath(repoRoot);
            addpath(fullfile(repoRoot, 'src'));
            app = playBlackjack(deckCodes, true);
            testCase.addTeardown(@() delete(app));
        end
    end

    methods (Test)
        function testPlayerNaturalBlackjack(testCase)
            app = testCase.launchFixedApp({'CA', 'CK', 'D2', 'D3'});

            testCase.press(app.Five);
            testCase.press(app.Deal);

            testCase.verifyEqual(app.PlayerMoney.Value, 107.5, 'AbsTol', 1e-6);
            testCase.verifyEqual(app.DealerTotal.Value, 5);
            testCase.verifyEqual(string(app.ThemesDropDown.Enable), "on");
            testCase.verifySubstring(string(app.Message.Text), "Blackjack");
        end

        function testDualBlackjackPush(testCase)
            app = testCase.launchFixedApp({'SA', 'SK', 'HA', 'HQ'});

            testCase.press(app.Twentyfive);
            testCase.press(app.Deal);

            testCase.verifyEqual(app.PlayerMoney.Value, 100, 'AbsTol', 1e-6);
            testCase.verifyEqual(app.DealerTotal.Value, 21);
            testCase.verifySubstring(string(app.Message.Text), "Push");
        end

        function testDealerDoubleAceAndSoft17(testCase)
            % Player 18; Dealer CA+DA = soft 12 -> hits D5 (soft 17) -> hits C2 (19)
            app = testCase.launchFixedApp({'C10', 'C8', 'CA', 'DA', 'D5', 'C2'});

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.STAND);

            testCase.verifyEqual(app.DealerTotal.Value, 19);
            testCase.verifyEqual(app.PlayerMoney.Value, 90, 'AbsTol', 1e-6);
        end

        function testDoubleDownPayout(testCase)
            % Red Hawk legal double-down fixture: 6S+5H + double KC = 21 vs D9+C7+H6 = 22
            app = testCase.launchFixedApp({'S6', 'H5', 'D9', 'C7', 'CK', 'H6'});

            testCase.press(app.Twentyfive);
            testCase.press(app.Deal);
            testCase.press(app.DoubleDown);

            testCase.verifyEqual(app.PlayerTotal.Value, 21);
            testCase.verifyEqual(app.DealerTotal.Value, 22);
            testCase.verifyEqual(app.PlayerMoney.Value, 150, 'AbsTol', 1e-6);
            testCase.verifySubstring(string(app.Message.Text), "+$50");
        end

        function testClearBetRefunds(testCase)
            app = testCase.launchFixedApp({'C2', 'C3', 'D4', 'D5'});

            testCase.press(app.Twentyfive);
            testCase.press(app.ClearBet);

            testCase.verifyEqual(app.PlayerMoney.Value, 100, 'AbsTol', 1e-6);
            testCase.verifyEqual(app.CurrentBet.Value, 0);
        end

        function testDoubleNeedsEnoughMoney(testCase)
            % All-in bet leaves $0, so Double Down and chips must stay disabled
            app = testCase.launchFixedApp({'S6', 'H5', 'D9', 'C7'});

            testCase.press(app.Hundo);
            testCase.press(app.Deal);

            testCase.verifyEqual(string(app.DoubleDown.Enable), "off");
            testCase.verifyEqual(string(app.Five.Enable), "off");
        end

        function testDoubleAfterSplit(testCase)
            % Hand 1: 8+3+K = 21 doubled ($20); Hand 2: 8+J = 18 ($10); dealer 17
            app = testCase.launchFixedApp({'S8', 'H8', 'C10', 'D7', 'C3', 'SJ', 'CK'});

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.Split);
            testCase.press(app.DoubleDown);

            testCase.verifyEqual(app.PlayerMoney.Value, 70, 'AbsTol', 1e-6);
            testCase.verifyEqual(app.CurrentBet.Value, 30);

            testCase.press(app.STAND);
            testCase.verifyEqual(app.PlayerMoney.Value, 130, 'AbsTol', 1e-6);
        end

        function testSplitAcesStaySoft(testCase)
            % Hand 1: A+5 = soft 16, then K = hard 16 (not a bust)
            app = testCase.launchFixedApp({'CA', 'DA', 'C10', 'D7', 'C5', 'D6', 'CK'});

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.Split);
            testCase.press(app.HIT);

            testCase.verifyEqual(app.PlayerTotal.Value, 16);
        end

        function testDealerCardShownOnBust(testCase)
            app = testCase.launchFixedApp({'CK', 'D5', 'C10', 'D7', 'HK'});

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.HIT);

            testCase.verifyEqual(app.DealerTotal.Value, 17);
            testCase.verifyEqual(app.PlayerMoney.Value, 90, 'AbsTol', 1e-6);
        end

        function testSplitWithBustAndWin(testCase)
            % Split 8s vs dealer C10+D7 (17): Hand 1 gets C5 (13) and busts on CK;
            % Hand 2 gets SJ (18) and beats 17. Net $0 change ($100).
            app = testCase.launchFixedApp({'S8', 'H8', 'C10', 'D7', 'C5', 'SJ', 'CK'});

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.Split);
            testCase.press(app.HIT);
            testCase.press(app.STAND);

            testCase.verifyEqual(app.DealerTotal.Value, 17);
            testCase.verifyEqual(app.PlayerMoney.Value, 100, 'AbsTol', 1e-6);
            testCase.verifySubstring(string(app.Message.Text), "Hand 1: Bust");
            testCase.verifySubstring(string(app.Message.Text), "Hand 2: Win");
        end

        function testReloadAvailableAtTwoFifty(testCase)
            % Round 1: Win $5 natural -> $107.50
            % Round 2: Wager $105 and lose -> $2.50 (below $5 chip) -> Reload enabled
            deck = {'CA', 'CK', 'D2', 'D3', 'C10', 'C6', 'D10', 'D9'};
            app = testCase.launchFixedApp(deck);

            testCase.press(app.Five);
            testCase.press(app.Deal);
            testCase.verifyEqual(app.PlayerMoney.Value, 107.5, 'AbsTol', 1e-6);

            testCase.press(app.Hundo);
            testCase.press(app.Five);
            testCase.press(app.Deal);
            testCase.press(app.STAND);

            testCase.verifyEqual(app.PlayerMoney.Value, 2.5, 'AbsTol', 1e-6);
            testCase.verifyEqual(string(app.ReloadBankroll.Enable), "on");

            testCase.press(app.ReloadBankroll);
            testCase.verifyEqual(app.PlayerMoney.Value, 100, 'AbsTol', 1e-6);
        end

        function testSplitContinuesPastThreeHits(testCase)
            deck = {'C3', 'D3', 'C10', 'D7', 'C2', 'D5', 'H2', 'S2', 'H3', 'S3'};
            app = testCase.launchFixedApp(deck);

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.Split);

            % Three hits bring Hand 1 from 5 to 12; HIT must remain enabled
            testCase.press(app.HIT);
            testCase.press(app.HIT);
            testCase.press(app.HIT);
            testCase.verifyEqual(app.PlayerTotal.Value, 12);
            testCase.verifyEqual(string(app.HIT.Enable), "on");

            % Fourth hit draws S3 -> 15
            testCase.press(app.HIT);
            testCase.verifyEqual(app.PlayerTotal.Value, 15);
        end

        function testLongSingleHandPastSevenHits(testCase)
            deck = {'CA', 'DA', 'C10', 'D7', 'HA', 'SA', 'C2', 'D2', 'H2', 'S2', 'C3', 'D3'};
            app = testCase.launchFixedApp(deck);

            testCase.press(app.Ten);
            testCase.press(app.Deal);

            for k = 1:7
                testCase.press(app.HIT);
            end
            testCase.verifyEqual(app.PlayerTotal.Value, 15);
            testCase.verifyEqual(string(app.HIT.Enable), "on");

            % Eighth hit reaches 18 and beats dealer 17
            testCase.press(app.HIT);
            testCase.verifyEqual(app.PlayerTotal.Value, 18);
            testCase.press(app.STAND);

            testCase.verifyEqual(app.DealerTotal.Value, 17);
            testCase.verifyEqual(app.PlayerMoney.Value, 110, 'AbsTol', 1e-6);
        end

        function testLongDealerHandPastSevenHits(testCase)
            deck = {'C10', 'C6', 'C2', 'D2', 'H2', 'S2', 'C3', 'CA', 'DA', 'HA', 'SA', 'D3'};
            app = testCase.launchFixedApp(deck);

            testCase.press(app.Ten);
            testCase.press(app.Deal);
            testCase.press(app.STAND);

            % Dealer must draw 8 hit cards through 15 to 18 and beat player 16
            testCase.verifyEqual(app.DealerTotal.Value, 18);
            testCase.verifyEqual(app.PlayerMoney.Value, 90, 'AbsTol', 1e-6);
        end

        function testReserveBoundaryExact22AndReshuffle(testCase)
            % 30 unique prefix cards consumed across 7 rounds (6 pushes + 1 bust),
            % leaving exactly 22 cards for a 20-card split round with no mid-round reshuffle,
            % followed by a reshuffle before the next round (only 2 cards left < 22).
            prefix30 = { ...
                'C10', 'D10', 'H10', 'S10', ...
                'CJ',  'DJ',  'HJ',  'SJ',  ...
                'CQ',  'DQ',  'HQ',  'SQ',  ...
                'CK',  'DK',  'HK',  'SK',  ...
                'C9',  'C8',  'H9',  'H8',  ...
                'D9',  'D8',  'S9',  'S8',  ...
                'S6',  'S5',  'C7',  'D7', 'H7', 'S7'};
            tail22 = { ...
                'C4', 'D4', 'C2', 'D2', 'D3', 'S3', ...
                'H4', 'C5', 'H3', ...
                'S4', 'D5', 'H5', ...
                'H2', 'S2', 'C3', 'CA', 'DA', 'HA', 'SA', 'C6', ...
                'D6', 'H6'};
            app = testCase.launchFixedApp([prefix30 tail22]);

            for r = 1:6
                testCase.press(app.Five);
                testCase.press(app.Deal);
                testCase.press(app.STAND);
            end
            testCase.verifyEqual(app.PlayerMoney.Value, 100, 'AbsTol', 1e-6);

            testCase.press(app.Five);
            testCase.press(app.Deal);
            testCase.press(app.HIT);
            testCase.press(app.HIT);
            testCase.verifyEqual(app.PlayerMoney.Value, 95, 'AbsTol', 1e-6);

            % Round 8 starts with 22 cards remaining: must NOT reshuffle, draws 20 cards
            testCase.press(app.Five);
            testCase.press(app.Deal);
            testCase.press(app.Split);
            testCase.press(app.HIT);
            testCase.press(app.HIT);
            testCase.press(app.HIT);
            testCase.press(app.STAND);
            testCase.press(app.HIT);
            testCase.press(app.HIT);
            testCase.press(app.HIT);

            testCase.verifyEqual(app.DealerTotal.Value, 21);
            testCase.verifyEqual(app.PlayerMoney.Value, 90, 'AbsTol', 1e-6);

            % Round 9 has only 2 cards remaining (<22): reshuffles to start (20 vs 20)
            testCase.press(app.Five);
            testCase.press(app.Deal);
            testCase.verifyEqual(app.PlayerTotal.Value, 20);
            testCase.press(app.STAND);
            testCase.verifyEqual(app.DealerTotal.Value, 20);
            testCase.verifyEqual(app.PlayerMoney.Value, 90, 'AbsTol', 1e-6);
        end

        function testReshuffleWith21Left(testCase)
            % Six 4-card pushes (24) plus one 7-card bust = 31 used, 21 left (<22)
            app = testCase.launchFixedApp({ ...
                'C10', 'D10', 'H10', 'S10', 'CJ', 'DJ', 'HJ', 'SJ', ...
                'CQ', 'DQ', 'HQ', 'SQ', 'CK', 'DK', 'HK', 'SK', ...
                'C9', 'C8', 'H9', 'H8', 'D9', 'D8', 'S9', 'S8', ...
                'S6', 'S5', 'C7', 'D7', 'S2', 'S3', 'H7'});

            for r = 1:6
                testCase.press(app.Five);
                testCase.press(app.Deal);
                testCase.press(app.STAND);
            end

            testCase.press(app.Five);
            testCase.press(app.Deal);
            for k = 1:3
                testCase.press(app.HIT);
            end

            % Next deal has 21 cards left (<22) -> must reshuffle back to C10+D10 = 20
            testCase.press(app.Five);
            testCase.press(app.Deal);
            testCase.verifyEqual(app.PlayerTotal.Value, 20);
        end

        function testThemeChangesTableArt(testCase)
            app = testCase.launchFixedApp({'C2', 'C3', 'D4', 'D5'});

            testCase.choose(app.ThemesDropDown, 'Red Hawk');
            testCase.verifySubstring(string(app.Background.ImageSource), "red-felt.jpg");
            testCase.verifySubstring(string(app.Five.ImageSource), "red-hawk");
            testCase.verifySubstring(string(app.Card1.ImageSource), "black-back.png");

            testCase.choose(app.ThemesDropDown, 'Sky River');
            testCase.verifySubstring(string(app.Background.ImageSource), "baby-blue-felt.jpg");
            testCase.verifySubstring(string(app.Five.ImageSource), "sky-river");
            testCase.verifySubstring(string(app.Card1.ImageSource), "blue-back.png");
        end

        function testInvalidFixedDeckRejected(testCase)
            repoRoot = fileparts(fileparts(mfilename('fullpath')));
            addpath(repoRoot);
            addpath(fullfile(repoRoot, 'src'));

            testCase.verifyError(@() playBlackjack([1.5 2], true), 'BlackjackApp:InvalidDeck');
            testCase.verifyError(@() playBlackjack([NaN 2], true), 'BlackjackApp:InvalidDeck');
            testCase.verifyError(@() playBlackjack([1 1], true), 'BlackjackApp:InvalidDeck');
        end
    end
end
