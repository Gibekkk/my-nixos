{
  # Intel thermal daemon: keeps the CPU below its hard throttling point by
  # lowering power limits (RAPL) / P-states early, for fewer sudden slowdowns
  # under long loads. Works alongside power-profiles-daemon.
  services.thermald.enable = true;
}
