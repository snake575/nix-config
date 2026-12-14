{ ... }:

{
  programs.codex = {
    enable = true;
    package = null;
    mutableSettings = true;

    # Trusted personal workstations. These values are reapplied on every switch.
    settings = {
      approval_policy = "never";
      sandbox_mode = "danger-full-access";
      web_search = "live";
      features.memories = true;
      memories = {
        generate_memories = true;
        use_memories = true;
      };
      agents.max_concurrent_threads_per_session = 6;
    };
  };
}
