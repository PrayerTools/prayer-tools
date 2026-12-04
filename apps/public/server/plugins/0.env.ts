// Every process.env read goes through C++ to the system environment, and
// Nitro re-applies environment overrides to the runtime config on every
// request. A plain copy, made once at startup, turns those reads into
// ordinary property lookups.
export default defineNitroPlugin(() => {
  process.env = { ...process.env }
})
