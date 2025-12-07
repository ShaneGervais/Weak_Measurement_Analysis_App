classdef mesure_faible_app_v3 < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                        matlab.ui.Figure
        FileConventionEditField_2       matlab.ui.control.EditField
        FileConventionEditField_2Label  matlab.ui.control.Label
        BrowseButton_2                  matlab.ui.control.Button
        CalibrationfolderEditField      matlab.ui.control.EditField
        CalibrationfolderEditFieldLabel  matlab.ui.control.Label
        rotateQWP2CheckBox              matlab.ui.control.CheckBox
        rotateHWPCheckBox               matlab.ui.control.CheckBox
        rotateQWP1CheckBox              matlab.ui.control.CheckBox
        SetatEditField_3                matlab.ui.control.NumericEditField
        SetatEditField_3Label           matlab.ui.control.Label
        QuarterwaveplateCheckBox_3      matlab.ui.control.CheckBox
        SetatEditField_2                matlab.ui.control.NumericEditField
        SetatEditField_2Label           matlab.ui.control.Label
        HalfwaveplateCheckBox           matlab.ui.control.CheckBox
        SetatEditField                  matlab.ui.control.NumericEditField
        SetatEditFieldLabel             matlab.ui.control.Label
        QuarterwaveplateCheckBox        matlab.ui.control.CheckBox
        ClearButton                     matlab.ui.control.Button
        InputstateparametersaHbVLabel   matlab.ui.control.Label
        DataanalysisparametersLabel     matlab.ui.control.Label
        OscilloscopeparametersLabel     matlab.ui.control.Label
        EXmesure_faible_H_5cmassumingeachfiletobe__degcsvLabel  matlab.ui.control.Label
        FourierfittypeEditField         matlab.ui.control.EditField
        FourierfittypeEditFieldLabel    matlab.ui.control.Label
        DelayfoundGauge                 matlab.ui.control.SemicircularGauge
        DelayfoundLabel                 matlab.ui.control.Label
        FinddelayButton                 matlab.ui.control.StateButton
        BrowseButton                    matlab.ui.control.Button
        PourcentageofdatafitEditField   matlab.ui.control.NumericEditField
        PourcentageofdatafitLabel       matlab.ui.control.Label
        StepratioEditFieldLabel         matlab.ui.control.Label
        DurationEditField               matlab.ui.control.NumericEditField
        DurationEditFieldLabel          matlab.ui.control.Label
        StepratioEditField              matlab.ui.control.NumericEditField
        OrderoffitEditField             matlab.ui.control.NumericEditField
        OrderoffitEditFieldLabel        matlab.ui.control.Label
        ResolutionEditField             matlab.ui.control.NumericEditField
        ResolutionEditFieldLabel        matlab.ui.control.Label
        RecLengthEditField              matlab.ui.control.NumericEditField
        RecLengthEditFieldLabel         matlab.ui.control.Label
        FileConvenCaliEditField         matlab.ui.control.EditField
        FileConvenCaliEditFieldLabel    matlab.ui.control.Label
        FolderPathEditField             matlab.ui.control.EditField
        FolderPathEditFieldLabel        matlab.ui.control.Label
        UITable                         matlab.ui.control.Table
        UIAxes4_2                       matlab.ui.control.UIAxes
        UIAxes4                         matlab.ui.control.UIAxes
        UIAxes3                         matlab.ui.control.UIAxes
        UIAxes2                         matlab.ui.control.UIAxes
        UIAxes                          matlab.ui.control.UIAxes
    end


    % properties (Access = private)
    %     UpdateTimer % Timer object to update the TextArea
    % end
    
    methods (Access = private)
       
        function moyen_depl = load_data(app, distances, time_depl, folder_path, start, duration, name_conv)
            sprintf('Loading data for folder: %s-----------------------------------------------------------------------------------------', folder_path);
            sprintf('With naming convention: %s------------------------------------------------------------------------------------------', name_conv);
            moyen_depl = cell(1, length(distances));
            disp('Degrees to look at:');
            distances

            for i = 1:length(distances)
                try
                    f = sprintf('%s_%s_deg_*.csv', name_conv, distances{i});
                    depl_files = dir(fullfile(folder_path, f));

                    if isempty(depl_files)
                        user_response = questdlg(['No files matching the pattern were found for: ' f ' Do you want to proceed?'], ...
                                             'No Files Found', ...
                                             'Yes', 'No', 'No');
                        if strcmp(user_response, 'No')
                            error('MATLAB:NoFilesFound', 'User chose not to proceed.');
                        else
                            continue;
                        end
                    end

                catch exception
                    disp(['Error: ' exception.message]);
                    return;
                end

                num_depl_files = length(depl_files);
                depl_data = cell(num_depl_files, 1);
                
                for j = 1:num_depl_files
                    try
                        depl_filepath = fullfile(folder_path, depl_files(j).name);
                        %ydepl_data = load(depl_filepath);
                        data = readmatrix(depl_filepath);
                        time_data = data(:,1);
                        ydepl_data = data(:,2);
                    catch load_exception
                        disp(['Error loading file: ' depl_files(j).name]);
                        continue;
                    end
                    N = length(ydepl_data);
                    startpoint_depl = 1+((start*N)/duration);
                    endpoint_depl = ((duration*N)/duration);

                    ydepl_data = ydepl_data(startpoint_depl:endpoint_depl);
            
                    %ydepl_data = ydepl_data/trapz(time_depl, ydepl_data); %FIX THIS
                    try
                        ydepl_data = smooth(ydepl_data/trapz(time_depl, ydepl_data)); %FIX THIS
                    catch norm_exception
                        disp(['Error normalising file: ' depl_files(j).name]);
                        disp(['Size of time: ' size(time_depl)]);
                        disp(['Size of the data file: ' size(ydepl_data)]);
                        return;
                    end

                    depl_data{j, i} = smooth(ydepl_data(:,1));
                    %scatter(time_depl, depl_data{j, i});
                    %hold on;

                %hold on;
                end
                moyen_depl{i} = sum(cat(3, depl_data{:}), 3)/num_depl_files;
            end

        end

        function moyen_depl = load_data_single_col(app, distances, time_depl, folder_path, start, duration, name_conv)
            sprintf('Loading single column data for folder: %s-----------------------------------------------------------------------------------------', folder_path)
            sprintf('With naming convention: %s------------------------------------------------------------------------------------------', name_conv);
            moyen_depl = cell(1, length(distances));
            disp('Degrees to look at:');
            distances

            for i = 1:length(distances)
                try
                    f = sprintf('%s_%s_deg_*.csv', name_conv, distances{i});
                    depl_files = dir(fullfile(folder_path, f));

                    if isempty(depl_files)
                        user_response = questdlg(['No files matching the pattern were found for: ' f ' Do you want to proceed?'], ...
                                             'No Files Found', ...
                                             'Yes', 'No', 'No');
                        if strcmp(user_response, 'No')
                            error('MATLAB:NoFilesFound', 'User chose not to proceed.');
                        else
                            continue;
                        end
                    end

                catch exception
                    disp(['Error: ' exception.message]);
                    return;
                end

                num_depl_files = length(depl_files);

                %depl_data = cell(num_depl_files, length(distances));
                depl_data = cell(num_depl_files, 1);
                
                for j = 1:num_depl_files
                    try
                        depl_filepath = fullfile(folder_path, depl_files(j).name);
                        ydepl_data = load(depl_filepath);
                        %data = readmatrix(depl_filepath);
                        %time_data = data(:,1);
                        %ydepl_data = data(:,2);
                    catch load_exception
                        disp(['Error loading file: ' depl_files(j).name]);
                        continue;
                    end
                    N = length(ydepl_data);
                    startpoint_depl = 1+((start*N)/duration);
                    endpoint_depl = ((duration*N)/duration);

                    ydepl_data = ydepl_data(startpoint_depl:endpoint_depl);
            
                    %ydepl_data = ydepl_data/trapz(time_depl, ydepl_data); %FIX THIS
                    try
                        ydepl_data = smooth(ydepl_data/trapz(time_depl, ydepl_data)); %FIX THIS
                    catch norm_exception
                        disp(['Error normalising file: ' depl_files(j).name]);
                        disp(['Size of time: ' size(time_depl)]);
                        disp(['Size of the data file: ' size(ydepl_data)]);
                        return;
                    end

                    depl_data{j, i} = smooth(ydepl_data(:,1));
                    %scatter(time_depl, depl_data{j, i});
                    %hold on;

                %hold on;
                end
                moyen_depl{i} = sum(cat(3, depl_data{:}), 3)/num_depl_files;
            end

        end

        function find_delays(app, distances, calibrated_distances, moyen_depl, calibrated_depl, time_depl, pourcentage, steps, order_fit)
            
            disp('Finding delays--------------------------------------------------------------------------------');

            start_degree = 0;
            end_degree = 2*(str2double(distances{end}) - str2double(distances{1}));
            moyen_depl_diff = cell(1, length(distances));
            cali_depl_diff = cell(1, length(calibrated_distances));
            td_reduced = cell(1, length(distances));
            cali_td_reduced = cell(1, length(distances));
            fit_depl_values = cell(1, length(distances));
            cali_fit_depl_values = cell(1, length(distances));
            depl_t = zeros(1, length(distances));%[]
            cali_depl_t = zeros(1, length(calibrated_distances));%[]
            times = zeros(1, length(distances));%[]
            times_cali = zeros(1, length(calibrated_distances));
            
            disp('Finding measured times----------------------------------------------------------------------------------------------');
            for k = 1:length(distances)
                
                try
                    %moyen_depl_diff{1,k} = moyen_depl{1,k};
                    moyen_depl_diff{1,k} = smooth(gradient(moyen_depl{1,k})./gradient(time_depl));
                catch derivative_exception
                    disp(['Error calculating derivative for k = ' distances(k) ': ' derivative_exception.message]);
                    return;
                end

                moyen_depl_diff{1,k} = smooth(moyen_depl_diff{1,k}./max(moyen_depl_diff{1,k})); %normalise by max
                %moyen_depl_diff{1,k} = moyen_depl_diff{1,k}/trapz(time_depl, moyen_depl_diff{1,k}); %normalise by integration
                

                min_y = (pourcentage*max(moyen_depl_diff{1,k}))/100;
                min_x = 0;
                max_x = 10;
                td_min_index_first = find(moyen_depl_diff{1,k}>=min_y & time_depl >= min_x & time_depl<=max_x, 1, 'first');
                td_min_index_last = find(moyen_depl_diff{1,k}>=min_y & time_depl >= min_x & time_depl<=max_x, 1, 'last');
    
                if isempty(td_min_index_last) | isempty(td_min_index_first)
                    disp(['At k = ' distances(k) ' pas thresholds' min_y 'and ' min_x '. Automatically set to 0' ])
                    times(k) = 0;
                    %times(end) = []; 
                    %delays(end) =[];
                    %distances(end) = [];
                else

                    td_start = time_depl(td_min_index_first);
                    td_end = time_depl(td_min_index_last);
    
                    %temp = linspace(td_start, td_end, steps);
                    temp = td_start:steps:td_end;
    
                    td_reduced{1,k} = temp;
                    %disp(order_fit)

                    try
                        
                        %fit_results = fit_deriv(app, time_depl, moyen_depl_diff{1,k}, min_y, order_fit);
                        %fit_results = polyfit(time_depl, moyen_depl_diff{1,k}, order_fit);
                        fit_results = app.create_fit(time_depl, moyen_depl_diff{1,k}, min_y, order_fit);
                    catch fitting_exception
                        disp([fitting_exception.message]);
                        return;
                    end
                    fit_depl_values{1, k} =  polyval(coeffvalues(fit_results), td_reduced{1,k}, order_fit); 

                    coefficients = fit_results;
                    %fit_depl_values{1, k} = polyval(coefficients, td_reduced{1,k}, order_fit);
                    current_fit_values = fit_depl_values{1,k};
                    
                    try
                        [max_d, idx_d] = app.my_max(current_fit_values);
                    catch max_exception
                        disp(['Error finding the max at k = ' distances(k) ': ' max_exception.message]);
                        return;
                    end
                    %idx_d
                    depl_t(k) = temp(idx_d);
                    times(k) = depl_t(k);
                end
            end
            disp('----------------------------------------------------------------------------------------------');
            disp('Measured times:')
            times

            disp('Finding measured calibrated times----------------------------------------------------------------------------------------------');
            for i = 1:length(calibrated_distances)
                try
                    %moyen_depl_diff{1,k} = moyen_depl{1,k};
                    cali_depl_diff{1,i} = smooth(gradient(calibrated_depl{1,i})./gradient(time_depl));
                catch derivative_exception
                    disp(['Error calculating derivative for k = ' calibrated_distances(i) ': ' derivative_exception.message]);
                    return;
                end

                cali_depl_diff{1,i} = smooth(cali_depl_diff{1,i}./max(cali_depl_diff{1,i})); %normalise by max
                %moyen_depl_diff{1,k} = moyen_depl_diff{1,k}/trapz(time_depl, moyen_depl_diff{1,k}); %normalise by integration
                

                min_y = (pourcentage*max(cali_depl_diff{1,i}))/100;
                min_x = 0;
                max_x = 10;
                td_min_index_first = find(cali_depl_diff{1,i}>=min_y & time_depl >= min_x & time_depl<=max_x, 1, 'first');
                td_min_index_last = find(cali_depl_diff{1,i}>=min_y & time_depl >= min_x & time_depl<=max_x, 1, 'last');
    
                if isempty(td_min_index_last) | isempty(td_min_index_first)
                    disp(['At i = ' calibrated_distances(i) ' pas thresholds' min_y 'and ' min_x '. Automatically set to 0' ])
                    times_cali(i) = 0;
                    %times(end) = []; 
                    %delays(end) =[];
                    %distances(end) = [];
                else

                    td_start = time_depl(td_min_index_first);
                    td_end = time_depl(td_min_index_last);
    
                    %temp = linspace(td_start, td_end, steps);
                    temp = td_start:steps:td_end;
    
                    cali_td_reduced{1,i} = temp;

                    try
                        
                        %fit_results = fit_deriv(app, time_depl, moyen_depl_diff{1,k}, min_y, order_fit);
                        %fit_results = polyfit(time_depl, moyen_depl_diff{1,k}, order_fit);
                        cali_fit_results = app.create_fit(time_depl, cali_depl_diff{1,i}, min_y, order_fit);
                    catch fitting_exception
                        disp([fitting_exception.message]);
                        return;
                    end
                    cali_fit_depl_values{1, i} =  polyval(coeffvalues(cali_fit_results), cali_td_reduced{1,i}, order_fit); 

                    coefficients = cali_fit_results;
                    %fit_depl_values{1, k} = polyval(coefficients, td_reduced{1,k}, order_fit);
                    cali_current_fit_values = cali_fit_depl_values{1,i};
                    
                    try
                        [max_d, idx_d] = app.my_max(cali_current_fit_values);
                    catch max_exception
                        disp(['Error finding the max at k = ' distances(i) ': ' max_exception.message]);
                        return;
                    end
                    %idx_d
                    cali_depl_t(i) = temp(idx_d);
                    times_cali(i) = cali_depl_t(i)
                end
            end
            disp('----------------------------------------------------------------------------------------------');
            disp('Calibrated times measured:')
            times_cali

            %----------------------------------------------------------------------------------------------------------------------------------------
             
        
            %length(times_cali)
            if length(calibrated_distances) ~= length(times_cali)
               error('Error: Arrays degrees and delays found (times) are not the same.');
            else
               cali_delays = times_cali - min(times_cali);%- times(index)
            end
            disp('----------------------------------------------------------------------------------------------');
            disp('calibrated delays:')
            cali_delays

            %length(times)
            if length(distances) ~= length(times)
               error('Error: Arrays degrees and delays found (times) are not the same.');
            else
               %delays = (times - min(times))%+max(cali_delays)/2%- times(index)
               offset_v = min(times) - min(times_cali)
               offset_h = max(times) - max(times_cali)
               tau_calibrated = max(times_cali) - min(times_cali)
               times = times% - offset_h*0.9
               times_cali
               %something = (max(times_cali) - times) - (times - min(times_cali))
               delays = times - min(times)% + (tau_calibrated/2)*0.9%(tau_calibrated - (max(times) - times))/2
            end

            disp('----------------------------------------------------------------------------------------------');
            disp('measured delays:')
            delays

            disp('Plotting derivative of pulses with its fit----------------------------------------------------------------------------------------------');

            for k = 1:length(distances)
                fit_depl_values{1,k} = fit_depl_values{1,k}./max(fit_depl_values{1,k});
                plot(app.UIAxes, time_depl, moyen_depl_diff{1, k}, 'DisplayName', ['Deriv Depl ' distances{k}]);  
                hold(app.UIAxes, 'on');
                plot(app.UIAxes, td_reduced{1,k}, fit_depl_values{1,k})
                hold(app.UIAxes, 'on');
            end
            %legend(app.UIAxes, 'Location', 'best');
            %title(app.UIAxes, 'Dérivée des données et son fit');
            xlabel(app.UIAxes, "time (ns)");
            ylabel(app.UIAxes, "Norm intensity a.u.");
            app.UIAxes.Title.String = '';
            app.UIAxes.LineWidth = 1.5;
            app.UIAxes.FontSize = 15;  % Set the font size for tick labels
            app.UIAxes.XLabel.FontSize = 15;  % Font size for x-axis label
            app.UIAxes.YLabel.FontSize = 15;  % Font size for y-axis label
            disp('Exporting derivative plot----------------------------------------------------------------------------------------------');
            exportgraphics(app.UIAxes, '/Users/shanegervais/Documents/OneDrive/Discussion_resultat/measurements/path4_long_delays.png', 'Resolution', 400);
            disp('Done!');
            
            %---------------------------------------------------------------------------------------------------------
            degree_column = cell(length(distances), 1);

            for i = 1:length(distances)
                degree_column{i} = distances{i};
            end
            
            degrees = linspace(start_degree, end_degree, length(distances));

            disp('Plotting sphere poincarre and retrieving a and b parameters-----------------------------------------');
            [epsi, a, b] = app.find_ellipticity(degrees);
            app.UIAxes3.Title.String = '';
            app.UIAxes3.LineWidth = 1.5;
            app.UIAxes3.FontSize = 15;  % Set the font size for tick labels
            app.UIAxes3.XLabel.FontSize = 15;  % Font size for x-axis label
            app.UIAxes3.YLabel.FontSize = 15;  % Font size for y-axis label
            disp('Exporting sphere to png-----------------------------------------------------------------------------------');
            
            exportgraphics(app.UIAxes3, '/Users/shanegervais/Documents/OneDrive/Discussion_resultat/measurements/path4_long_sphere.png', 'Resolution', 400);
            
            disp('Done, exporting!');
            disp('Making table-----------------------------------------------------------------------------------------');
            app.UITable.Data = [degree_column, num2cell(delays'), num2cell(epsi')];
            disp('Done making the table!');
            delai_trouve = (delays(1))*1e3;
            uncertainty_offset_delay = ((delays(1) - delays(end))/2)*1e2;

            disp('Finding Fourier fit for derived delays----------------------------------------------------------------------------------------------');

            [xData, yData] = prepareCurveData( degrees, delays);

            % Set up fittype and options.
            type = app.FourierfittypeEditField.Value
            ft = fittype(type);
            opts = fitoptions( 'Method', 'NonlinearLeastSquares' );
            opts.Display = 'Off';


            [fit_results_fourier, gof] = fit( xData, yData, ft);
            coefficients = coeffvalues(fit_results_fourier)
            coefficients_to_sum = coefficients(1:end-2)
            sum_of_coefficients = sum(coefficients_to_sum)

            delai = max(cali_delays);
            real_part = @(a, b, c, d, w, x) a + b.*cos(w.*x) + c.*sin(w.*x) + d.*cos(w.*x) ;

            [theory_exp, coef_t] = fit(xData, yData, real_part, 'StartPoint', [0, 0, 0, 0, 2]);
            
            degrees = degrees.*(pi/180);

            [alpha, beta] = app.find_polarisation_params(delays, max(cali_delays));

            mu = 1;
            nu = 1;

            t_exp = app.partie_reel(a.*mu, b.*nu, delai);
            y_fourier = feval(fit_results_fourier, xData);
            y_exp = feval(theory_exp, xData);
            
            %normalise
            t_exp = t_exp;%./max(t_exp);
            yData = (yData);%./max(yData);
            y_fourier = (y_fourier);%./max(y_fourier);
            y_exp = (y_exp);%./max(y_exp);

            degrees = degrees.*(180/pi);

            disp('Plotting delays---------------------------------------------------------------------------------');
            scatter(app.UIAxes2, xData, yData, 'b', '+', 'DisplayName', 'Data');
            %hold(app.UIAxes2, 'on');
            %plot(app.UIAxes2, xData, y_fourier, 'r', 'DisplayName', 'Fourier Fit');
            %xlabel(app.UIAxes2, 'Angle \theta, de l''état d''entrée |\psi_{i}^{t}(\theta)\rangle (deg)', 'Interpreter', 'tex');
            xlabel(app.UIAxes2, 'Angle $\theta$ of the input state $|\psi_{i}(\theta)\rangle$ (deg)', 'Interpreter', 'latex');
            %ylabel(app.UIAxes2, 'Delai \langle \hat{t} \rangle (ns)', 'Interpreter', 'tex');
            ylabel(app.UIAxes2, "Delays (ns)", 'Interpreter', 'latex');
            app.UIAxes2.Title.String = '';
            %legend(app.UIAxes2, 'Location', 'best');
            app.UIAxes2.LineWidth = 1.5;
            app.UIAxes2.FontSize = 15;  % Set the font size for tick labels
            app.UIAxes2.XLabel.FontSize = 15;  % Font size for x-axis label
            app.UIAxes2.YLabel.FontSize = 15;  % Font size for y-axis label
            exportgraphics(app.UIAxes2, '/Users/shanegervais/Documents/OneDrive/Discussion_resultat/measurements/path4_long_delai_data.png', 'Resolution', 400);

            coef_of_theory = coeffvalues(fit_results_fourier)
            coef_theory_to_sum = coef_of_theory(1:2)*2*1000
            
            app.DelayfoundGauge.Value = delai_trouve;
            delai=delai*1e12
            compare = (abs(delai_trouve - delai)/delai)*100;

            uncertainty_label = num2str(uncertainty_offset_delay);

            compare_label = num2str(compare);
            delay_label = num2str(delai_trouve);

            app.DelayfoundLabel.Text = ['Found delay: ' delay_label ' +/- ' uncertainty_label ' ps w/ ' compare_label '% from theory'];
            
            
            disp('Plotting data for the weak value--------------------------------------------------------------');
            scatter(app.UIAxes4, degrees, real(alpha), 'blue', '+', 'DisplayName', 'Données de la valeur faible');
            hold(app.UIAxes4, 'on');
            plot(app.UIAxes4, degrees, real(a).^2, 'm', 'DisplayName', 'Trace théorique de a^2');
            %scatter(app.UIAxes4, degrees, real(beta), 'red', 'DisplayName', 'Re(b)');
            %xlabel(app.UIAxes4, "Angle $\theta$, de l'état d'entrée $|\psi_{i}^{t}(\theta)>$ (deg)", 'Interpreter', 'latex');
            %xlabel(app.UIAxes4, "Angle $\theta$, de l'état d'entrée $|\psi_{i}^{t}(\theta)\rangle$ (deg)", 'Interpreter', 'latex');
            %xlabel(app.UIAxes4, 'Angle \theta, of the input state |\psi_{i}^{t}(\theta)\rangle (deg)', 'Interpreter', 'tex');
            xlabel(app.UIAxes4, 'Angle $\theta$ of the input state $|\psi_{i}(\theta)\rangle$ (deg)', 'Interpreter', 'latex');
            %ylabel(app.UIAxes4, 'Valeur faible $\Re(<\hat{\pi}_{W}>)$', 'Interpreter', 'latex');
            ylabel(app.UIAxes4, 'Weak value $\Re(\langle\hat{\pi}_{W}\rangle)$', 'Interpreter', 'latex');
            %legend(app.UIAxes4, 'Location', 'best');
            ylim(app.UIAxes4, [0,1]);
            app.UIAxes4.Title.String = '';
            app.UIAxes4.LineWidth = 1.5;
            app.UIAxes4.FontSize = 15;  % Set the font size for tick labels
            app.UIAxes4.XLabel.FontSize = 15;  % Font size for x-axis label
            app.UIAxes4.YLabel.FontSize = 15;  % Font size for y-axis label
            exportgraphics(app.UIAxes4, '/Users/shanegervais/Documents/OneDrive/Discussion_resultat/measurements/path4_long_weak_value.png', 'Resolution', 400);

            disp('Plotting modulus of a------------------------------------------------------------------------');
            scatter(app.UIAxes4_2, degrees, sqrt(real(alpha)), 'blue', '+', 'DisplayName', 'a');
            hold(app.UIAxes4_2, 'on');
            plot(app.UIAxes4_2, degrees, abs(real(a)), 'm', 'DisplayName', 'Theory');
            %scatter(app.UIAxes4, degrees, real(beta), 'red', 'DisplayName', 'Re(b)');
            %xlabel(app.UIAxes4_2, "Angle $\theta$, de l'état d'entrée |\psi_{i}^{t}(\theta)>$ (deg)", 'Interpreter', 'latex');
            xlabel(app.UIAxes4_2, 'Angle $\theta$ of the input state $|\psi_{i}(\theta)\rangle$ (deg)', 'Interpreter', 'latex');
            %ylabel(app.UIAxes4_2, "Racine de la valeur faible $\Re(<\hat{\pi}_{W}>)$", 'Interpreter', 'latex');
            ylabel(app.UIAxes4_2, "Probability amplitude $|a|$", 'Interpreter', 'latex');
            ylim(app.UIAxes4_2, [0,1]);
            app.UIAxes4_2.Title.String = '';
            app.UIAxes4_2.LineWidth = 1.5;
            app.UIAxes4_2.FontSize = 15;  % Set the font size for tick labels
            app.UIAxes4_2.XLabel.FontSize = 15;  % Font size for x-axis label
            app.UIAxes4_2.YLabel.FontSize = 15;  % Font size for y-axis label
            exportgraphics(app.UIAxes4_2, '/Users/shanegervais/Documents/OneDrive/Discussion_resultat/measurements/path4_long_mod_a.png', 'Resolution', 400);
            
            %legend(app.UIAxes4_2, 'Location', 'best');

            disp('End of find delay function-------------------------------------------------------------------');
        end

        function [epsi, a, b] = find_ellipticity(app, degree)
            disp('Finding ellipicity and parameters of a and b theoretically-----------------------------------------------');
            degree = (pi/180)*degree; %change to radians
            epsi = zeros(1, length(degree));
            a = zeros(1, length(degree));
            b = zeros(1, length(degree));
            j_0 = app.J_ThetaEpsilon(0, 0);
            
            if app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox.Value == 1 && app.QuarterwaveplateCheckBox.Value == 0 && app.QuarterwaveplateCheckBox_3.Value == 0 && app.rotateQWP1CheckBox.Value == 0 && app.rotateQWP2CheckBox.Value == 0         
                r = zeros(1, length(degree));
                for i = 1:length(degree)
                    %disp('im in')
                    R0 = app.Retardeur(0, pi, degree(i));
                    R0_deg = app.Retardeur(0, pi, degree(i)/2);
                    j_1 = R0*j_0;
                    j_1_deg = R0_deg*j_0;
                    a(i) = j_1_deg(1);
                    b(i) = j_1_deg(2);
                    r = app.XYZPoincare_J(j_1);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_1);
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
                
                    
            elseif app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox.Value == 1 && app.QuarterwaveplateCheckBox.Value == 0 && app.QuarterwaveplateCheckBox_3.Value == 1 && app.rotateQWP1CheckBox.Value == 0 && app.rotateQWP2CheckBox.Value == 0 
                for i = 1:length(degree)
                    R0 = app.Retardeur(0, pi, degree(i));
                    j_1 = R0*j_0;
                    R1 = app.Retardeur(0, pi/2, app.SetatEditField_3.Value*pi/180);
                    j_2 = R1*j_1;

                    R0_deg = app.Retardeur(0, pi, degree(i)/2);
                    j_1_deg = R0_deg*j_0;
                    R1_deg = app.Retardeur(0, pi/2, app.SetatEditField_3.Value*pi/180);
                    j_2_deg = R1_deg*j_1_deg;
                    
                    a(i) = j_2_deg(1);%*exp(1i*degree(i))*(sqrt(2));
                    b(i) = j_2_deg(2);
                    r = app.XYZPoincare_J(j_2);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_2);
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
            elseif app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox.Value == 1 && app.QuarterwaveplateCheckBox.Value == 1 && app.QuarterwaveplateCheckBox_3.Value == 1 && app.rotateQWP1CheckBox.Value == 0 && app.rotateQWP2CheckBox.Value == 0 
                for i = 1:length(degree)
                    R0 = app.Retardeur(0, pi/2, app.SetatEditField.Value*pi/180);
                    j_1 = R0*j_0;
                    R1 = app.Retardeur(0, pi, degree(i));
                    j_2 = R1*j_1;
                    R2 = app.Retardeur(0, pi/2, app.SetatEditField_3.Value*pi/180);
                    j_3 = R2*j_2;

                    R0_deg = app.Retardeur(0, pi/2, app.SetatEditField.Value);
                    j_1_deg = R0_deg*j_0;
                    R1_deg = app.Retardeur(0, pi, degree(i)/2);
                    j_2_deg = R1_deg*j_1_deg;
                    R2_deg = app.Retardeur(0, pi/2, app.SetatEditField_3.Value);
                    j_3_deg = R2_deg*j_2_deg;

                    a(i) = j_3_deg(1);
                    b(i) = j_3_deg(2);

                    r = app.XYZPoincare_J(j_3);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_3)
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
            elseif app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox.Value == 0 && app.QuarterwaveplateCheckBox.Value == 1 && app.QuarterwaveplateCheckBox_3.Value == 1 && app.rotateQWP1CheckBox.Value == 0 && app.rotateQWP2CheckBox.Value == 1 
                for i = 1:length(degree)
                    R0 = app.Retardeur(0, pi/2, app.SetatEditField.Value*pi/180);
                    j_1 = R0*j_0;
                    R1 = app.Retardeur(0, pi, app.SetatEditField_2.Value*pi/180);
                    j_2 = R1*j_1;
                    R2 = app.Retardeur(0, pi/2, degree(i));
                    j_3 = R2*j_2;

                    R0_deg = app.Retardeur(0, pi/2, app.SetatEditField.Value);
                    j_1_deg = R0_deg*j_0;
                    R1_deg = app.Retardeur(0, pi, app.SetatEditField_2.Value);
                    j_2_deg = R1_deg*j_1_deg;
                    R2_deg = app.Retardeur(0, pi/2, degree(i)/2);
                    j_3_deg = R2_deg*j_2_deg;

                    a(i) = j_3_deg(1);
                    b(i) = j_3_deg(2);

                    r = app.XYZPoincare_J(j_3);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_3)
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
            elseif app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox == 1 && app.QuarterwaveplateCheckBox.Value == 1 && app.QuarterwaveplateCheckBox_3.Value == 0
                for i = 1:length(degree)
                    R0 = app.Retardeur(0, pi, degree(i));
                    j_1 = R0*j_0;

                    R0_deg = app.Retardeur(0, pi, degree(i)/2);
                    j_1_deg = R0_deg*j_0;

                    a(i) = j_1_deg(1);
                    b(i) = j_1_deg(2);

                    r = app.XYZPoincare_J(j_1);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_1)
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
            elseif app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox == 0 && app.QuarterwaveplateCheckBox.Value == 0 && app.rotateQWP1CheckBox.Value == 0 && app.QuarterwaveplateCheckBox_3.Value == 1 && app.rotateQWP2CheckBox.Value == 1
                for i = 1:length(degree)
                    R0 = app.Retardeur(0, pi, degree(i));
                    j_1 = R0*j_0;

                    R0_deg = app.Retardeur(0, pi, degree(i)/2);
                    j_1_deg = R0_deg*j_0;

                    a(i) = j_1_deg(1);
                    b(i) = j_1_deg(2);

                    r = app.XYZPoincare_J(j_1);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_1)
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
            elseif app.HalfwaveplateCheckBox.Value == 1 && app.rotateHWPCheckBox == 0 && app.QuarterwaveplateCheckBox.Value == 0 && app.rotateQWP1CheckBox.Value == 1 && app.QuarterwaveplateCheckBox_3.Value == 1 && app.rotateQWP2CheckBox.Value == 0
                for i = 1:length(degree)
                    R0 = app.Retardeur(0, pi, degree(i));
                    j_1 = R0*j_0;

                    R0_deg = app.Retardeur(0, pi, degree(i)/2);
                    j_1_deg = R0_deg*j_0;

                    a(i) = j_1_deg(1);
                    b(i) = j_1_deg(2);

                    r = app.XYZPoincare_J(j_1);
                    app.TracePointsSpherePoincare(r, 'r');
                    [sigma, pepsi, sens] = app.ThetaEpsilonSens_J(j_1)
                    epsi(i) = pepsi;
                end
                app.TracePointsSpherePoincare(r, 'r');
            else
                disp('error')
            end


        end

        function [max_value, idx_value] = my_max(app, array)
            idx_value = 1;
            max_value = array(1);
    
            for i = 2:length(array)
                if array(i) > max_value
                    max_value = array(i);
                    idx_value = i;
                end
            end

        end

        function Re = partie_reel(app, alpha, beta, tau)
            beta
            % tolerance = 1e-9; % Define a tolerance level
            % if all(abs(imag(beta)) < tolerance)
            %     disp('b is real')
            %     weak_value = alpha.^2 - alpha.*1i.*beta./2;%(abs(alpha).^2 + (3/2).*alpha.*conj(beta) - (1/2).*conj(alpha).*beta)./(abs(alpha).^2 + abs(beta).^2 + alpha.*conj(beta) + conj(alpha).*beta);
            %     Re = (tau).*real(weak_value)*(1e9);
            % else
            %     disp('b is not real')
            %     weak_value = (abs(alpha).^2 + (3/2).*alpha.*conj(beta) - (1/2).*conj(alpha).*beta)./(abs(alpha).^2 + abs(beta).^2 + alpha.*conj(beta) + conj(alpha).*beta);
            %     Re = (tau).*real(weak_value)*(1e9);
            % 
            % end
            stable = ones(1, length(alpha));
            weak_value = alpha.^2 - (alpha.*1i.*beta./2);%(abs(alpha).^2 + (3/2).*alpha.*conj(beta) - (1/2).*conj(alpha).*beta)./(abs(alpha).^2 + abs(beta).^2 + alpha.*conj(beta) + conj(alpha).*beta);
            Re = (tau).*real(weak_value)*(1e9);
        end
        
        function fit_data = fit_deriv(app, xData, yData, ymin, orderpoly)

            fitorder = sprintf('poly%d',orderpoly);
            ft = fittype( fitorder);
            excludedPoints = yData <= ymin;
            opts = fitoptions( 'Method', 'LinearLeastSquares' );
            opts.Exclude = excludedPoints;

            [fitresult, gof] = fit( xData, yData, ft, opts );
            fit_data = fitresult;
        end

        function fit_data = create_fit(app, xData, yData, ymin,orderpoly)
            fitorder = sprintf('poly%d',orderpoly);
            ft = fittype( fitorder);
            excludedPoints = yData <= ymin;
            opts = fitoptions( 'Method', 'LinearLeastSquares' );
            opts.Exclude = excludedPoints;

            [fitresult, gof] = fit( xData, yData, ft, opts );
            fit_data = fitresult;
        end

        function phi = Phi_J(app, J)
            %PHI_J Summary of this function goes here
            %   Detailed explanation goes here
            phi_x = 2*(abs(J(1,1))*angle(J(1,1)));%atan(imag(J(1,1))/real(J(1,1)));
            phi_y = 2*(abs(J(2,1))*angle(J(2,1)));%atan(imag(J(2,1))/real(J(2,1)));
            phi = (phi_y - phi_x);
        end

        function [J] = J_ThetaEpsilon(app,Theta,Epsilon)
            %trouve le vecteur de Jones à partir des paramètres Thea (angle
            %d'inclinaison) et Epsilon (angle du rapport axe_mineur/axe_majeur) 

            J(1,1)=cos(Theta)*cos(Epsilon)+1i*sin(Theta)*sin(Epsilon);
            J(2,1)=sin(Theta)*cos(Epsilon)-1i*cos(Theta)*sin(Epsilon);
            phi=angle(J(1,1));
            J=J*exp(-1i*phi);
        end

        function [R] = Retardeur(app, phi_x,phi_y,phi)
            %phi = angle que fait l'axe x du retardeur par rapport 
            %à l'axe x du référentiel

            a=exp(i*phi_x)*cos(phi)^2+exp(i*phi_y)*sin(phi)^2;
            b=(exp(i*phi_x)-exp(i*phi_y))*cos(phi)*sin(phi);
            c=b;
            d=exp(i*phi_x)*sin(phi)^2+exp(i*phi_y)*cos(phi)^2;

            R=[a b; c d];
        end

        function [r] = XYZPoincare_J(app, J)
            %trouve les coordonnées x,y et z sur la sphère de Poincaré
            %à partir du vecteur de Jones J
            [Theta,Epsilon,Sens]=app.ThetaEpsilonSens_J(J);
            r(1)=cos(2*Theta)*cos(2*Epsilon);
            r(2)=sin(2*Theta)*cos(2*Epsilon);
            r(3)=sin(2*Epsilon);
        end

        function [Theta,Epsilon,Sens] = ThetaEpsilonSens_J(app, J)
            [Psi, Delta] = app.PsiDelta_J(J);
            Theta=1/2*atan2(sin(2*Psi)*cos(Delta),cos(2*Psi));
            Epsilon=-1/2*asin(sin(2*Psi)*sin(Delta));
            Sens=sign(Epsilon);
        end

        function [Psi, Delta] = PsiDelta_J(app, J)
            Eo=dot(J,J);
            Eox=norm(J(1));
            Eoy=norm(J(2));
            Psi=pi/2;
            if Eox~=0 
                Psi=atan(Eoy/Eox);
            end
            Delta=angle(J(2)/J(1));
        end

        function [] = TracePointsSpherePoincare(app, r, colour)

            [x, y, z] = sphere(50);
            surf(app.UIAxes3, x, y, z, 'FaceAlpha', 0.1, 'EdgeColor', 'none');
            axis(app.UIAxes3, 'equal');
            N=size(r,1);
            %hold(app.UIAxes3, 'on');

            plot3(app.UIAxes3, [-1, 1], [0, 0], [0, 0], 'k', 'LineWidth', 1.5); % X-axis
            plot3(app.UIAxes3, [0, 0], [-1, 1], [0, 0], 'k', 'LineWidth', 1.5); % Y-axis
            plot3(app.UIAxes3, [0, 0], [0, 0], [-1, 1], 'k', 'LineWidth', 1.5); % Z-axis

            labels = {'H', 'V', 'D', 'A', 'R', 'L'};
            points = [
                1, 0, 0;  % H
                -1, 0, 0; % V
                0, 1, 0;  % D
                0, -1, 0; % A
                0, 0, 1;  % R
                0, 0, -1; % L
            ];
            %hold(app.UIAxes3, 'on');
            scatter3(app.UIAxes3, points(:,1), points(:,2), points(:,3), 100, 'k', 'filled');
            for i = 1:length(labels)
                text(app.UIAxes3, points(i,1), points(i,2), points(i,3), [' ' labels{i}], 'FontSize', 20, 'Color', 'k');
            end

            for i = 1:N
                hold(app.UIAxes3, 'on');
                scatter3(app.UIAxes3, r(i,1), r(i,2), r(i,3), 50, colour, 'filled');
            end

            xlabel(app.UIAxes3, '$S_{1}$', 'Interpreter','latex');
            ylabel(app.UIAxes3, '$S_{2}$', 'Interpreter','latex');
            zlabel(app.UIAxes3, '$S_{3}$', 'Interpreter','latex');

            grid(app.UIAxes3, 'on');
            
        end

        function [a, b] = find_polarisation_params(app, delays, delai_strength)
            disp('finding weak value-------------------------------------------------------------------');
            %a = (weak_value.*(1./sqrt(N)));%.*(delai_strength./delays);
            %b = (1-weak_value).*(1./sqrt(N));%.*(delai_strength./delays);

            a = (delays./delai_strength);
            %a = (a./max(a));
            %a = (a)-a/2;
            
            b = sqrt(1-abs(a));
            b = b./max(b);
        end

    
    end

    
    methods (Access = public)
        % Other methods...

        function updateKernelInfo(app, kernelInfo)
            app.KernelTextArea.Value = kernelInfo;
        end

        % function cleanupFcn(app)
        %     % Stop the diary
        %     diary off;
        % 
        %     % Stop and delete the timer
        %     stop(app.UpdateTimer);
        %     delete(app.UpdateTimer);
        % 
        %     % Optionally delete the diary file
        %     if isfile('commandWindowOutput.txt')
        %         delete('commandWindowOutput.txt');
        %     end
        % end
    end
   
    

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: BrowseButton
        function BrowseButtonPushed(app, event)
             selectedFolder = uigetdir('', 'Select a Folder');
         
             if isequal(selectedFolder, 0)
                 return;
             end
         
             app.FolderPathEditField.Value = selectedFolder;
        end

        % Value changed function: FinddelayButton
        function FinddelayButtonValueChanged(app, event)
            disp('find delai button pushed!');
            disp('-------------------------------------------------------');
            try
                folder_path = app.FolderPathEditField.Value;
    
                if exist(folder_path, 'dir') ~= 7
                    error('MATLAB:dir:InvalidDir', 'The specified folder path %s does not exist.', folder_path);
                end
    
            catch exception
                disp(['Error for folder path: ' exception.message]);
                return;
            end

            try
                calibration_path = app.CalibrationfolderEditField.Value;
    
                if exist(calibration_path, 'dir') ~= 7
                    error('MATLAB:dir:InvalidDir', 'The specified calibration folder %s does not exist.', calibration_path);
                end
    
            catch exception
                disp(['Error for calibration folder: ' exception.message]);
                return;
            end
            
            % Retrieve values from the edit fields
            %degreesText = app.DegreesEditField.Value;
            resolution = app.ResolutionEditField.Value;
            step_ratio = app.StepratioEditField.Value;
            order_fit = app.OrderoffitEditField.Value;
            rec_length = app.RecLengthEditField.Value;
            pourcentage = app.PourcentageofdatafitEditField.Value;
            duration = app.DurationEditField.Value;
            name_conv = app.FileConventionEditField_2.Value
            cali_name_conv = app.FileConvenCaliEditField.Value


            files = dir(fullfile(folder_path, [name_conv '_*.csv']));
            calibration_files = dir(fullfile(calibration_path, [cali_name_conv '_*.csv']));

            % Extract degrees from file names
            degrees = zeros(1, numel(files));
            for i = 1:numel(files)
                fileName = files(i).name;
                [~, fileName, ~] = fileparts(fileName);  % Remove file extension
                parts = strsplit(fileName, '_');
    
                % Find and extract degrees
                degIndex = find(contains(parts, 'deg'));
                degrees(i) = str2double(parts{degIndex - 1});
            end

            calibration_degrees = zeros(1, numel(calibration_files));
            for i = 1:numel(calibration_files)
                fileName = calibration_files(i).name;
                [~, fileName, ~] = fileparts(fileName);  % Remove file extension
                parts = strsplit(fileName, '_');
    
                % Find and extract degrees
                degIndex = find(contains(parts, 'deg'));
                calibration_degrees(i) = str2double(parts{degIndex - 1});
            end

            % Remove duplicates and sort the degrees numerically
            uniqueSortedDegrees = unique(degrees);
            uniqueSortedCalibrationDegrees = unique(calibration_degrees);

            % Convert the unique sorted degrees back to strings
            uniqueSortedDegreesStrings = arrayfun(@num2str, uniqueSortedDegrees, 'UniformOutput', false);
            distances = uniqueSortedDegreesStrings

            uniqueSortedCalibrationDegreesStrings = arrayfun(@num2str, uniqueSortedCalibrationDegrees, 'UniformOutput', false);
            calibration_distances = uniqueSortedCalibrationDegreesStrings
            %-------------------------------------------------------------------------------------------------------------------------------------------
            start = 0;
            
            steps = resolution/step_ratio;
            
            %-------------------------------------------------------------------------------------------------------------------------------------------
            time_depl = linspace(start, duration, rec_length);

            %-------------------------------------------------------------------------------------------------------------------------------------------
            disp('Calling load data for calibrated distances')
            cali_name_conv
            calibrated_depl = app.load_data(calibration_distances, time_depl, calibration_path, start, duration, cali_name_conv);
            name_conv
            disp('Calling load data for measured distances')
            moyen_depl = app.load_data(distances, time_depl, folder_path, start, duration, name_conv) %MUST RETURN A CELL
            %calibrated_depl = app.load_data(calibration_distances, time_depl, calibration_path, start, duration, cali_name_conv);
            time_depl = time_depl';

            %-------------------------------------------------------------------------------------------------------------------------------------------
            
            app.find_delays(distances, calibration_distances, moyen_depl, calibrated_depl, time_depl, pourcentage, steps, order_fit)

            
            %-------------------------------------------------------------------------------------------------------------------------------------------
            

        end

        % Button pushed function: ClearButton
        function ClearButtonPushed(app, event)
            %clear all;
            clc;
            cla(app.UIAxes, 'reset');
            cla(app.UIAxes2, 'reset');
            cla(app.UIAxes3, 'reset');
            cla(app.UIAxes4, 'reset');
            cla(app.UIAxes4_2, 'reset');
            %cla(app.UIAxes2_2, 'reset');
            app.DelayfoundLabel.Text = 'Delay found: ';
            cla(app.DelayfoundGauge, 'reset');
            app.DelayfoundGauge.Value = 0;
            cla(app.UITable, 'reset');
            app.UITable.Data = {};
            
            %app.DurationEditField.Value = 0;
            %app.OrderoffitEditField.Value = 0;
            %app.PositionofVEditField.Value = 0;
            %app.PourcentageofdatafitEditField.Value = 0;
            %app.RecLengthEditField.Value = 0;
            %app.ResolutionEditField.Value = 0;
            %app.StepratioEditField.Value = 0;
        end

        % Button pushed function: BrowseButton_2
        function BrowseButton_2Pushed(app, event)
            selectedFolder = uigetdir('', 'Select a Folder');
         
             if isequal(selectedFolder, 0)
                 return;
             end
         
             app.CalibrationfolderEditField.Value = selectedFolder;
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 1657 1176];
            app.UIFigure.Name = 'MATLAB App';

            % Create UIAxes
            app.UIAxes = uiaxes(app.UIFigure);
            title(app.UIAxes, 'Title')
            xlabel(app.UIAxes, 'X')
            ylabel(app.UIAxes, 'Y')
            zlabel(app.UIAxes, 'Z')
            app.UIAxes.Position = [1074 796 530 348];

            % Create UIAxes2
            app.UIAxes2 = uiaxes(app.UIFigure);
            title(app.UIAxes2, 'Title')
            xlabel(app.UIAxes2, 'X')
            ylabel(app.UIAxes2, 'Y')
            zlabel(app.UIAxes2, 'Z')
            app.UIAxes2.Position = [1074 386 530 368];

            % Create UIAxes3
            app.UIAxes3 = uiaxes(app.UIFigure);
            title(app.UIAxes3, 'Title')
            xlabel(app.UIAxes3, 'X')
            ylabel(app.UIAxes3, 'Y')
            zlabel(app.UIAxes3, 'Z')
            app.UIAxes3.Position = [1074 12 529 359];

            % Create UIAxes4
            app.UIAxes4 = uiaxes(app.UIFigure);
            title(app.UIAxes4, 'Title')
            xlabel(app.UIAxes4, 'X')
            ylabel(app.UIAxes4, 'Y')
            zlabel(app.UIAxes4, 'Z')
            app.UIAxes4.Position = [537 12 519 359];

            % Create UIAxes4_2
            app.UIAxes4_2 = uiaxes(app.UIFigure);
            title(app.UIAxes4_2, 'Title')
            xlabel(app.UIAxes4_2, 'X')
            ylabel(app.UIAxes4_2, 'Y')
            zlabel(app.UIAxes4_2, 'Z')
            app.UIAxes4_2.Position = [9 12 519 359];

            % Create UITable
            app.UITable = uitable(app.UIFigure);
            app.UITable.ColumnName = {'Degree'; 'Delay'; 'Eliptsity'};
            app.UITable.RowName = {};
            app.UITable.Position = [488 386 568 634];

            % Create FolderPathEditFieldLabel
            app.FolderPathEditFieldLabel = uilabel(app.UIFigure);
            app.FolderPathEditFieldLabel.HorizontalAlignment = 'right';
            app.FolderPathEditFieldLabel.Position = [26 1123 67 22];
            app.FolderPathEditFieldLabel.Text = 'Folder Path';

            % Create FolderPathEditField
            app.FolderPathEditField = uieditfield(app.UIFigure, 'text');
            app.FolderPathEditField.Position = [100 1123 893 21];

            % Create FileConvenCaliEditFieldLabel
            app.FileConvenCaliEditFieldLabel = uilabel(app.UIFigure);
            app.FileConvenCaliEditFieldLabel.HorizontalAlignment = 'right';
            app.FileConvenCaliEditFieldLabel.Position = [0 1060 95 22];
            app.FileConvenCaliEditFieldLabel.Text = 'File Conven. Cali';

            % Create FileConvenCaliEditField
            app.FileConvenCaliEditField = uieditfield(app.UIFigure, 'text');
            app.FileConvenCaliEditField.Position = [102 1061 954 21];

            % Create RecLengthEditFieldLabel
            app.RecLengthEditFieldLabel = uilabel(app.UIFigure);
            app.RecLengthEditFieldLabel.HorizontalAlignment = 'right';
            app.RecLengthEditFieldLabel.Position = [33 934 66 13];
            app.RecLengthEditFieldLabel.Text = 'Rec Length';

            % Create RecLengthEditField
            app.RecLengthEditField = uieditfield(app.UIFigure, 'numeric');
            app.RecLengthEditField.Position = [104 929 89 23];

            % Create ResolutionEditFieldLabel
            app.ResolutionEditFieldLabel = uilabel(app.UIFigure);
            app.ResolutionEditFieldLabel.HorizontalAlignment = 'right';
            app.ResolutionEditFieldLabel.Position = [36 898 62 19];
            app.ResolutionEditFieldLabel.Text = 'Resolution';

            % Create ResolutionEditField
            app.ResolutionEditField = uieditfield(app.UIFigure, 'numeric');
            app.ResolutionEditField.Position = [104 895 88 24];

            % Create OrderoffitEditFieldLabel
            app.OrderoffitEditFieldLabel = uilabel(app.UIFigure);
            app.OrderoffitEditFieldLabel.HorizontalAlignment = 'right';
            app.OrderoffitEditFieldLabel.Position = [38 799 62 22];
            app.OrderoffitEditFieldLabel.Text = 'Order of fit';

            % Create OrderoffitEditField
            app.OrderoffitEditField = uieditfield(app.UIFigure, 'numeric');
            app.OrderoffitEditField.Position = [106 799 86 22];

            % Create StepratioEditField
            app.StepratioEditField = uieditfield(app.UIFigure, 'numeric');
            app.StepratioEditField.Position = [103 768 89 21];

            % Create DurationEditFieldLabel
            app.DurationEditFieldLabel = uilabel(app.UIFigure);
            app.DurationEditFieldLabel.HorizontalAlignment = 'right';
            app.DurationEditFieldLabel.Position = [42 862 57 22];
            app.DurationEditFieldLabel.Text = 'Duration';

            % Create DurationEditField
            app.DurationEditField = uieditfield(app.UIFigure, 'numeric');
            app.DurationEditField.Position = [105 862 88 23];

            % Create StepratioEditFieldLabel
            app.StepratioEditFieldLabel = uilabel(app.UIFigure);
            app.StepratioEditFieldLabel.HorizontalAlignment = 'right';
            app.StepratioEditFieldLabel.Position = [42 770 56 17];
            app.StepratioEditFieldLabel.Text = 'Step ratio';

            % Create PourcentageofdatafitLabel
            app.PourcentageofdatafitLabel = uilabel(app.UIFigure);
            app.PourcentageofdatafitLabel.HorizontalAlignment = 'right';
            app.PourcentageofdatafitLabel.Position = [13 727 82 30];
            app.PourcentageofdatafitLabel.Text = {'Pourcentage '; 'of data fit'};

            % Create PourcentageofdatafitEditField
            app.PourcentageofdatafitEditField = uieditfield(app.UIFigure, 'numeric');
            app.PourcentageofdatafitEditField.Position = [107 727 84 30];

            % Create BrowseButton
            app.BrowseButton = uibutton(app.UIFigure, 'push');
            app.BrowseButton.ButtonPushedFcn = createCallbackFcn(app, @BrowseButtonPushed, true);
            app.BrowseButton.Position = [993 1122 63 22];
            app.BrowseButton.Text = 'Browse';

            % Create FinddelayButton
            app.FinddelayButton = uibutton(app.UIFigure, 'state');
            app.FinddelayButton.ValueChangedFcn = createCallbackFcn(app, @FinddelayButtonValueChanged, true);
            app.FinddelayButton.Text = 'Find delay';
            app.FinddelayButton.Position = [270 727 193 27];

            % Create DelayfoundLabel
            app.DelayfoundLabel = uilabel(app.UIFigure);
            app.DelayfoundLabel.HorizontalAlignment = 'center';
            app.DelayfoundLabel.Position = [57 394 374 22];
            app.DelayfoundLabel.Text = 'Delay found :';

            % Create DelayfoundGauge
            app.DelayfoundGauge = uigauge(app.UIFigure, 'semicircular');
            app.DelayfoundGauge.Limits = [0 1000];
            app.DelayfoundGauge.Position = [13 432 463 250];

            % Create FourierfittypeEditFieldLabel
            app.FourierfittypeEditFieldLabel = uilabel(app.UIFigure);
            app.FourierfittypeEditFieldLabel.HorizontalAlignment = 'right';
            app.FourierfittypeEditFieldLabel.Position = [6 692 83 22];
            app.FourierfittypeEditFieldLabel.Text = 'Fourier fit type';

            % Create FourierfittypeEditField
            app.FourierfittypeEditField = uieditfield(app.UIFigure, 'text');
            app.FourierfittypeEditField.Position = [104 693 88 20];

            % Create EXmesure_faible_H_5cmassumingeachfiletobe__degcsvLabel
            app.EXmesure_faible_H_5cmassumingeachfiletobe__degcsvLabel = uilabel(app.UIFigure);
            app.EXmesure_faible_H_5cmassumingeachfiletobe__degcsvLabel.Position = [9 998 354 22];
            app.EXmesure_faible_H_5cmassumingeachfiletobe__degcsvLabel.Text = 'EX: mesure_faible_H_5cm (assuming each file to be *_#_deg.csv)';

            % Create OscilloscopeparametersLabel
            app.OscilloscopeparametersLabel = uilabel(app.UIFigure);
            app.OscilloscopeparametersLabel.Position = [21 965 204 30];
            app.OscilloscopeparametersLabel.Text = {'Oscilloscope parameters'; '-------------------------------------------'};

            % Create DataanalysisparametersLabel
            app.DataanalysisparametersLabel = uilabel(app.UIFigure);
            app.DataanalysisparametersLabel.Position = [20 820 214 30];
            app.DataanalysisparametersLabel.Text = {'Data analysis parameters'; '--------------------------------------------'};

            % Create InputstateparametersaHbVLabel
            app.InputstateparametersaHbVLabel = uilabel(app.UIFigure);
            app.InputstateparametersaHbVLabel.Position = [254 965 216 30];
            app.InputstateparametersaHbVLabel.Text = {'Input state parameters (a|H> + b|V>)'; '---------------------------------------------'};

            % Create ClearButton
            app.ClearButton = uibutton(app.UIFigure, 'push');
            app.ClearButton.ButtonPushedFcn = createCallbackFcn(app, @ClearButtonPushed, true);
            app.ClearButton.Position = [269 693 194 27];
            app.ClearButton.Text = 'Clear';

            % Create QuarterwaveplateCheckBox
            app.QuarterwaveplateCheckBox = uicheckbox(app.UIFigure);
            app.QuarterwaveplateCheckBox.Text = 'Quarter waveplate';
            app.QuarterwaveplateCheckBox.Position = [246 942 214 25];

            % Create SetatEditFieldLabel
            app.SetatEditFieldLabel = uilabel(app.UIFigure);
            app.SetatEditFieldLabel.HorizontalAlignment = 'right';
            app.SetatEditFieldLabel.Position = [264 908 37 22];
            app.SetatEditFieldLabel.Text = 'Set at';

            % Create SetatEditField
            app.SetatEditField = uieditfield(app.UIFigure, 'numeric');
            app.SetatEditField.Position = [316 906 146 26];

            % Create HalfwaveplateCheckBox
            app.HalfwaveplateCheckBox = uicheckbox(app.UIFigure);
            app.HalfwaveplateCheckBox.Text = 'Half waveplate';
            app.HalfwaveplateCheckBox.Position = [246 870 214 25];

            % Create SetatEditField_2Label
            app.SetatEditField_2Label = uilabel(app.UIFigure);
            app.SetatEditField_2Label.HorizontalAlignment = 'right';
            app.SetatEditField_2Label.Position = [264 836 37 22];
            app.SetatEditField_2Label.Text = 'Set at';

            % Create SetatEditField_2
            app.SetatEditField_2 = uieditfield(app.UIFigure, 'numeric');
            app.SetatEditField_2.Position = [316 834 146 26];

            % Create QuarterwaveplateCheckBox_3
            app.QuarterwaveplateCheckBox_3 = uicheckbox(app.UIFigure);
            app.QuarterwaveplateCheckBox_3.Text = 'Quarter waveplate';
            app.QuarterwaveplateCheckBox_3.Position = [246 797 214 25];

            % Create SetatEditField_3Label
            app.SetatEditField_3Label = uilabel(app.UIFigure);
            app.SetatEditField_3Label.HorizontalAlignment = 'right';
            app.SetatEditField_3Label.Position = [264 763 37 22];
            app.SetatEditField_3Label.Text = 'Set at';

            % Create SetatEditField_3
            app.SetatEditField_3 = uieditfield(app.UIFigure, 'numeric');
            app.SetatEditField_3.Position = [316 761 146 26];

            % Create rotateQWP1CheckBox
            app.rotateQWP1CheckBox = uicheckbox(app.UIFigure);
            app.rotateQWP1CheckBox.Text = 'rotate QWP(1)?';
            app.rotateQWP1CheckBox.Position = [372 942 104 22];

            % Create rotateHWPCheckBox
            app.rotateHWPCheckBox = uicheckbox(app.UIFigure);
            app.rotateHWPCheckBox.Text = 'rotate HWP?';
            app.rotateHWPCheckBox.Position = [372 871 91 22];

            % Create rotateQWP2CheckBox
            app.rotateQWP2CheckBox = uicheckbox(app.UIFigure);
            app.rotateQWP2CheckBox.Text = 'rotate QWP(2)?';
            app.rotateQWP2CheckBox.Position = [372 798 104 22];

            % Create CalibrationfolderEditFieldLabel
            app.CalibrationfolderEditFieldLabel = uilabel(app.UIFigure);
            app.CalibrationfolderEditFieldLabel.HorizontalAlignment = 'right';
            app.CalibrationfolderEditFieldLabel.Position = [-2 1089 97 22];
            app.CalibrationfolderEditFieldLabel.Text = 'Calibration folder';

            % Create CalibrationfolderEditField
            app.CalibrationfolderEditField = uieditfield(app.UIFigure, 'text');
            app.CalibrationfolderEditField.Position = [102 1089 891 21];

            % Create BrowseButton_2
            app.BrowseButton_2 = uibutton(app.UIFigure, 'push');
            app.BrowseButton_2.ButtonPushedFcn = createCallbackFcn(app, @BrowseButton_2Pushed, true);
            app.BrowseButton_2.Position = [992 1089 64 21];
            app.BrowseButton_2.Text = 'Browse';

            % Create FileConventionEditField_2Label
            app.FileConventionEditField_2Label = uilabel(app.UIFigure);
            app.FileConventionEditField_2Label.HorizontalAlignment = 'right';
            app.FileConventionEditField_2Label.Position = [8 1031 88 22];
            app.FileConventionEditField_2Label.Text = 'File Convention';

            % Create FileConventionEditField_2
            app.FileConventionEditField_2 = uieditfield(app.UIFigure, 'text');
            app.FileConventionEditField_2.Position = [103 1032 953 21];

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = mesure_faible_app_v3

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
