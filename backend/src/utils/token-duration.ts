const durationMultipliers: Record<string, number> = {
  s: 1,
  m: 60,
  h: 60 * 60,
  d: 24 * 60 * 60,
};

export function durationToSeconds(duration: string): number {
  const match = /^([1-9]\d*)([smhd])$/.exec(duration);
  if (!match) {
    throw new Error("Token duration must be a positive number with s, m, h, or d");
  }

  const seconds = Number(match[1]) * durationMultipliers[match[2]];
  if (!Number.isSafeInteger(seconds)) {
    throw new Error("Token duration exceeds the supported range");
  }
  return seconds;
}
