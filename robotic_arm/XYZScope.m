classdef XYZScope < matlab.System
    % Custom 3D Scope for X-Y-Z data in Simulink

    properties(Nontunable)
        ScopeName = 'XYZ Scope'; % Default, user can set different name
    end

    properties(Access = private)
        hFig    % Figure handle
        hAx     % Axes handle
        hLine   % Animated line handle
    end

    methods(Access = protected)
        function setupImpl(obj)
            % Create a unique figure name for each block
            figName = sprintf('%s %s', obj.ScopeName, char(obj.getFullName));

            obj.hFig = figure('Name', figName, 'NumberTitle','off');
            obj.hAx = axes('Parent', obj.hFig);
            grid(obj.hAx, 'on'); hold(obj.hAx, 'on');
            xlabel(obj.hAx,'X'); ylabel(obj.hAx,'Y'); zlabel(obj.hAx,'Z');
            view(obj.hAx, 3);

            obj.hLine = animatedline(obj.hAx, ...
                'LineWidth', 1.5, ...
                'Marker', 'o');
        end

        function stepImpl(obj, x, y, z)
            if isempty(obj.hLine) || ~isvalid(obj.hLine)
                setupImpl(obj);
            end
            addpoints(obj.hLine, x, y, z);
            drawnow limitrate;
        end

        function resetImpl(obj)
            if ~isempty(obj.hLine) && isvalid(obj.hLine)
                clearpoints(obj.hLine);
            end
        end

        function releaseImpl(obj)
            if ~isempty(obj.hFig) && isvalid(obj.hFig)
                close(obj.hFig);
            end
        end
    end

    methods (Access = private)
        function name = getFullName(obj)
            % Get Simulink block path (for uniqueness)
            name = get_param(bdroot,'Name'); % model name
            try
                name = get_param(obj.getSimulinkBlockHandle,'Name'); % block name
            catch
                % fallback if not running inside Simulink
                name = '';
            end
        end
    end
end
