load('binnedHr.mat');

%% Data start at june 16 2025 at 15:00 and end July 11 2025 at 17:00
log = RestrictBasedOnTime(datetime("06172025_180000","InputFormat","MMddyyyy_HHmmss","TimeZone","UTC") ...
    ,datetime("06182025_180000","InputFormat","MMddyyyy_HHmmss","TimeZone","UTC"),binnedHr.t);

binnedHr(log,:)

%%
box = 3;
log = RestrictBasedOnTime(datetime("07042025_140000","InputFormat","MMddyyyy_HHmmss","TimeZone","UTC") ...
    ,datetime("07042025_150000","InputFormat","MMddyyyy_HHmmss","TimeZone","UTC"),actigAllTables{1,box}.realTime);

pix = actigAllTables{1,box}.RawDifference(log,:);
tim = actigAllTables{1,box}.realTime(log,:);

max(find(pix))
tim(ans)


%%
log = RestrictBasedOnTime(datetime("07042025_140000","InputFormat","MMddyyyy_HHmmss","TimeZone","UTC") ...
    ,datetime("07042025_150000","InputFormat","MMddyyyy_HHmmss","TimeZone","UTC"),consolTablesAllRats{1}.UTC);

consolTablesAllRats{1}(log,2:end)