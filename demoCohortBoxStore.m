%% demoCohortBoxStore
% Small example showing numeric cohort/box access without loading Exp2 data.

demoIndBox = struct();
demoIndBox.C1.start = datetime(2025,6,16,16,0,0);
demoIndBox.C1.end = datetime(2025,6,20,23,59,59);
demoIndBox.C1.BB1.responder = "HR";
demoIndBox.C1.BB1.actig.Rawdata = table((1:3)', [10; 20; 30], ...
    'VariableNames', {'Hour', 'RawDifference'});
demoIndBox.C1.BB2.responder = "LR";

demoIndBox.C2.start = datetime(2025,6,23,16,0,0);
demoIndBox.C2.end = datetime(2025,6,27,17,0,0);
demoIndBox.C2.BB1.responder = "LR";

boxes = CohortBoxStore(demoIndBox);

% Read a whole box.
bb = boxes(1,1);

% Read nested data.
raw = boxes(1,1,"actig","Rawdata");

% Write nested data.
boxes(1,2,"actig","hrBin") = table((1:2)', [5; 7], ...
    'VariableNames', {'Hour', 'Sum'});

% Dot indexing after numeric indexing also works.
boxes(2,1).actig.Rawdata = table((1:2)', [100; 200], ...
    'VariableNames', {'Hour', 'RawDifference'});

% Convert back to the plain struct layout if you want to save it or use
% existing scripts.
demoIndBoxAgain = boxes.toStruct();

disp(bb)
disp(raw)
disp(demoIndBoxAgain.C1.BB2.actig.hrBin)
