## freehand ai coding agent
{ pkgs, lib, ... }:
let
  # "anthropic>=1.13,<2"
  old_anthropic = pkgs.python3Packages.anthropic.overridePythonAttrs (old: rec {
    version = "1.17.0";
    src = pkgs.python3Packages.fetchPypi {
      pname = "anthropic";
      inherit version;
      hash = "sha256-3Pd6dN3omp/RJAX8p5iwEnJaEH98lIhFQjSnTidcIWM=";
    };
    doCheck = false;
  });

  freehand-ai = pkgs.python3Packages.buildPythonApplication rec {
    pname = "freehand-ai";
    version = "0.2.0";
    pyproject = true;

    src = pkgs.python3Packages.fetchPypi {
      pname = "freehand_ai";
      inherit version;
      hash = "sha256-dHGU3qes+EQbWw8jOSSyCCkSlQITJcpYE7XlHjDnxAk=";
    };

    build-system = with pkgs.python3Packages; [
      setuptools
    ];

    #pythonRelaxDeps = [ "anthropic" ];  # to not to build old_anthropic
    dependencies = with pkgs.python3Packages; [
      #anthropic
      old_anthropic
      prompt-toolkit
      rich
      pillow
    ];

    # The full test suite expects dev/browser deps; keep it simple with an import check
    doCheck = false;
    pythonImportsCheck = [ "freehand" ];

    meta = with lib; {
      description = "An agent harness that leaves the decisions to the model, including what stays in its context";
      homepage = "https://github.com/microsoft/FreeHand";
      license = licenses.mit;
      mainProgram = "freehand";
      platforms = platforms.linux ++ platforms.darwin;
    };
  };
in
{
  environment.systemPackages = [ freehand-ai pkgs.git ];

  # Config, auth, sessions, and cached models.json live under FREEHAND_HOME.
  # For custom endpoints/providers, edit /workspace/.freehand/config.json.
  environment.variables = {
    FREEHAND_HOME = "/workspace/.freehand";
  };

  # Run after the virtiofs mount for /workspace is ready
  systemd.services.init-freehand-home = {
    description = "Create /workspace/.freehand directory";
    wantedBy = [ "multi-user.target" ];
    after = [ "workspace.mount" "local-fs.target" ];
    requires = [ "workspace.mount" ]; # Only if /workspace is in microvm.shares
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.coreutils}/bin/mkdir -p /workspace/.freehand";
      RemainAfterExit = true;
    };
  };
}
