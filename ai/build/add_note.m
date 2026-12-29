function add_note(sys, txt, pos)
%ADD_NOTE  Add a text annotation to a model/subsystem (cosmetic; never fails the build).
try
    a = Simulink.Annotation([sys '/' txt]);
    a.Position = [pos pos + [600 20]];
catch
end
end
