function plan = buildfile
    import matlab.buildtool.*;

    plan = buildplan();

    plan("ci:setup") = Task(Description="Initialize project and verify environment", Actions=@runTask);
    plan("ci:setup").Inputs = matlab.buildtool.io.File("buildfile.m");
    plan("ci:setup").Outputs = taskOutputFiles("ci:setup");

    plan = addTask(plan, "ci:check", "Run code quality checks", "ci:setup");

    plan = addTask(plan, "ci:test", "Run unit tests and collect results", "ci:check");

    plan = addTask(plan, "ci:report", "Generate test and quality report", "ci:test");

    plan = addTask(plan, "ci:package", "Package build artifacts", "ci:report");
end

function plan = addTask(plan, name, description, deps)
    import matlab.buildtool.*;

    plan(name) = Task(Description=description, Actions=@runTask);
    plan(name).Outputs = taskOutputFiles(name);

    if nargin > 3
        plan(name).Dependencies = deps;
        inputFiles = [];
        for i = 1:numel(deps)
            inputFiles = [inputFiles, taskOutputFiles(deps(i))];
        end
        plan(name).Inputs = inputFiles;
    end
end

function files = taskOutputFiles(taskName)
    taskPath = strrep(taskName, ":", filesep);
    parts = split(taskName, ":");
    leafName = parts{end};
    taskDir = fullfile("results", taskPath);
    files = matlab.buildtool.io.File(fullfile(taskDir, leafName + "_output.txt"));
end

function runTask(context)
    taskName = context.Task.Name;
    taskDir = fullfile(pwd, "results", strrep(taskName, ":", filesep));
    if ~isfolder(taskDir)
        mkdir(taskDir);
    end
    parts = split(taskName, ":");
    leafName = parts{end};
    ts = char(datetime("now"));

    fid = fopen(fullfile(taskDir, leafName + "_output.txt"), "w");
    fprintf(fid, "Task: %s\nDescription: %s\nCompleted at: %s\n", ...
        taskName, context.Task.Description, ts);
    fclose(fid);
end
