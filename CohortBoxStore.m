classdef CohortBoxStore < handle
    %COHORTBOXSTORE Numeric access wrapper for C#/BB# nested data structs.
    %
    % Example:
    %   box = CohortBoxStore(IndBox);
    %   bb2 = box(1,2);
    %   raw = box(1,2,"actig","Rawdata");
    %   box(1,2,"actig","hrBin") = binnedHr;
    %   IndBox = box.toStruct();

    properties (Access = private)
        Data struct = struct()
    end

    methods
        function obj = CohortBoxStore(data)
            if nargin > 0
                obj.Data = data;
                obj.refreshIndexes();
            end
        end

        function addCohort(obj, cohortNumber, cohortData)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                cohortData struct = struct()
            end

            obj.Data.(obj.cohortField(cohortNumber)) = cohortData;
            obj.refreshIndexes();
        end

        function cohortData = getCohort(obj, cohortNumber)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
            end

            cnam = obj.cohortField(cohortNumber);
            obj.mustHaveCohort(cnam);
            cohortData = obj.Data.(cnam);
        end

        function setCohort(obj, cohortNumber, cohortData)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                cohortData struct
            end

            obj.Data.(obj.cohortField(cohortNumber)) = cohortData;
            obj.refreshIndexes();
        end

        function setCohortField(obj, cohortNumber, fieldName, value)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                fieldName (1,1) string
                value
            end

            cnam = obj.cohortField(cohortNumber);
            if ~isfield(obj.Data, cnam)
                obj.Data.(cnam) = struct();
            end

            obj.Data.(cnam).(char(fieldName)) = value;
            obj.refreshIndexes();
        end

        function value = getCohortField(obj, cohortNumber, fieldName)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                fieldName (1,1) string
            end

            cnam = obj.cohortField(cohortNumber);
            fieldName = char(fieldName);
            obj.mustHaveCohort(cnam);

            if ~isfield(obj.Data.(cnam), fieldName)
                error("CohortBoxStore:UnknownCohortField", ...
                    "%s.%s does not exist.", cnam, fieldName);
            end

            value = obj.Data.(cnam).(fieldName);
        end

        function addBox(obj, cohortNumber, boxNumber, boxData)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                boxNumber (1,1) {mustBeInteger, mustBePositive}
                boxData struct = struct()
            end

            cnam = obj.cohortField(cohortNumber);
            if ~isfield(obj.Data, cnam)
                obj.Data.(cnam) = struct();
            end

            obj.Data.(cnam).(obj.boxField(boxNumber)) = boxData;
            obj.refreshIndexes();
        end

        function setRoot(obj, fieldName, value)
            arguments
                obj
                fieldName (1,1) string
                value
            end

            obj.Data.(char(fieldName)) = value;
            obj.refreshIndexes();
        end

        function value = getRoot(obj, fieldName)
            arguments
                obj
                fieldName (1,1) string
            end

            fieldName = char(fieldName);
            if ~isfield(obj.Data, fieldName)
                error("CohortBoxStore:UnknownRootField", ...
                    "Root field %s does not exist.", fieldName);
            end

            value = obj.Data.(fieldName);
        end

        function tf = hasCohort(obj, cohortNumber)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
            end

            tf = isfield(obj.Data, obj.cohortField(cohortNumber));
        end

        function tf = hasBox(obj, cohortNumber, boxNumber)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                boxNumber (1,1) {mustBeInteger, mustBePositive}
            end

            cnam = obj.cohortField(cohortNumber);
            tf = isfield(obj.Data, cnam) && isfield(obj.Data.(cnam), obj.boxField(boxNumber));
        end

        function names = cohortNames(obj)
            if isfield(obj.Data, "cohorts")
                names = obj.Data.cohorts;
            else
                names = obj.matchingFieldNames(obj.Data, "C");
            end
        end

        function names = boxNames(obj, cohortNumber)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
            end

            cnam = obj.cohortField(cohortNumber);
            obj.mustHaveCohort(cnam);

            if isfield(obj.Data.(cnam), "BBs")
                names = obj.Data.(cnam).BBs;
            else
                names = obj.matchingFieldNames(obj.Data.(cnam), "BB");
            end
        end

        function value = get(obj, cohortNumber, boxNumber, path)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                boxNumber (1,1) {mustBeInteger, mustBePositive}
            end
            arguments (Repeating)
                path
            end

            value = obj.getBox(cohortNumber, boxNumber);
            if ~isempty(path)
                value = obj.getFieldPath(value, path);
            end
        end

        function set(obj, cohortNumber, boxNumber, value, path)
            arguments
                obj
                cohortNumber (1,1) {mustBeInteger, mustBePositive}
                boxNumber (1,1) {mustBeInteger, mustBePositive}
                value
            end
            arguments (Repeating)
                path
            end

            cnam = obj.cohortField(cohortNumber);
            bnam = obj.boxField(boxNumber);
            if isempty(path)
                obj.Data.(cnam).(bnam) = value;
            else
                currentBox = obj.getBox(cohortNumber, boxNumber);
                currentBox = obj.setFieldPath(currentBox, path, value);
                obj.Data.(cnam).(bnam) = currentBox;
            end
            obj.refreshIndexes();
        end

        function data = toStruct(obj)
            data = obj.Data;
        end

        function varargout = subsref(obj, S)
            if strcmp(S(1).type, "()")
                value = obj.parenReference(S(1).subs);
                if numel(S) > 1
                    value = builtin("subsref", value, S(2:end));
                end
                varargout{1} = value;
                return
            end

            if nargout == 0
                builtin("subsref", obj, S);
                return
            end

            [varargout{1:nargout}] = builtin("subsref", obj, S);
        end

        function obj = subsasgn(obj, S, value)
            if strcmp(S(1).type, "()")
                subs = S(1).subs;
                [cohortNumber, boxNumber, path] = obj.parseBoxSubs(subs);

                if numel(S) > 1
                    currentBox = obj.getBox(cohortNumber, boxNumber);
                    currentBox = builtin("subsasgn", currentBox, S(2:end), value);
                    obj.set(cohortNumber, boxNumber, currentBox);
                elseif isempty(path)
                    obj.set(cohortNumber, boxNumber, value);
                else
                    obj.set(cohortNumber, boxNumber, value, path{:});
                end
                return
            end

            obj = builtin("subsasgn", obj, S, value);
        end
    end

    methods (Access = private)
        function value = parenReference(obj, subs)
            if isscalar(subs)
                cnam = obj.cohortField(subs{1});
                obj.mustHaveCohort(cnam);
                value = obj.Data.(cnam);
                return
            end

            [cohortNumber, boxNumber, path] = obj.parseBoxSubs(subs);
            value = obj.get(cohortNumber, boxNumber, path{:});
        end

        function value = getBox(obj, cohortNumber, boxNumber)
            cnam = obj.cohortField(cohortNumber);
            bnam = obj.boxField(boxNumber);
            obj.mustHaveBox(cnam, bnam);
            value = obj.Data.(cnam).(bnam);
        end

        function [cohortNumber, boxNumber, path] = parseBoxSubs(obj, subs)
            if numel(subs) < 2
                error("CohortBoxStore:MissingBoxNumber", ...
                    "Use obj(cohortNumber, boxNumber) to access a box.");
            end

            cohortNumber = obj.parseNumber(subs{1}, "C");
            boxNumber = obj.parseNumber(subs{2}, "BB");
            path = subs(3:end);
        end

        function refreshIndexes(obj)
            cohortNames = obj.matchingFieldNames(obj.Data, "C");
            obj.Data.cohorts = cohortNames;

            for k = 1:numel(cohortNames)
                cnam = cohortNames{k};
                obj.Data.(cnam).BBs = obj.matchingFieldNames(obj.Data.(cnam), "BB");
            end
        end

        function mustHaveCohort(obj, cnam)
            if ~isfield(obj.Data, cnam)
                error("CohortBoxStore:UnknownCohort", ...
                    "Cohort %s does not exist.", cnam);
            end
        end

        function mustHaveBox(obj, cnam, bnam)
            obj.mustHaveCohort(cnam);
            if ~isfield(obj.Data.(cnam), bnam)
                error("CohortBoxStore:UnknownBox", ...
                    "%s.%s does not exist.", cnam, bnam);
            end
        end
    end

    methods (Static, Access = private)
        function field = cohortField(value)
            field = "C" + CohortBoxStore.parseNumber(value, "C");
            field = char(field);
        end

        function field = boxField(value)
            field = "BB" + CohortBoxStore.parseNumber(value, "BB");
            field = char(field);
        end

        function number = parseNumber(value, prefix)
            if isnumeric(value)
                number = value;
            else
                textValue = string(value);
                textValue = erase(textValue, string(prefix));
                number = str2double(textValue);
            end

            if ~isscalar(number) || isnan(number) || number < 1 || fix(number) ~= number
                error("CohortBoxStore:BadIndex", ...
                    "Expected a positive integer or a field name like %s1.", prefix);
            end
        end

        function names = matchingFieldNames(data, prefix)
            allNames = fieldnames(data);
            expression = "^" + regexptranslate("escape", prefix) + "\d+$";
            keep = ~cellfun("isempty", regexp(allNames, expression, "once"));
            names = allNames(keep);
            numbers = cellfun(@(x) str2double(erase(string(x), prefix)), names);
            [~, order] = sort(numbers);
            names = names(order);
        end

        function value = getFieldPath(value, path)
            for k = 1:numel(path)
                field = char(string(path{k}));
                if ~isfield(value, field)
                    error("CohortBoxStore:UnknownField", ...
                        "Field %s does not exist.", field);
                end
                value = value.(field);
            end
        end

        function data = setFieldPath(data, path, value)
            field = char(string(path{1}));
            if isscalar(path)
                data.(field) = value;
                return
            end

            if ~isfield(data, field) || ~isstruct(data.(field))
                data.(field) = struct();
            end
            data.(field) = CohortBoxStore.setFieldPath(data.(field), path(2:end), value);
        end
    end
end
