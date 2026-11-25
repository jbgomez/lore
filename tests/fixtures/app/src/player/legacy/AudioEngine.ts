// Legacy player. Everything goes through this one class and its string state.

export type EngineState =
  | "idle"
  | "loading"
  | "ready"
  | "playing"
  | "paused"
  | "ended"
  | "error";

type Listener = (state: EngineState) => void;

export class AudioEngine {
  state: EngineState = "idle";
  private element: HTMLAudioElement | null = null;
  private listeners: Listener[] = [];

  load(src: string): void {
    this.element = new Audio(src);
    this.set("loading");
    this.element.addEventListener("canplay", () => this.set("ready"));
    this.element.addEventListener("ended", () => this.set("ended"));
    this.element.addEventListener("error", () => this.set("error"));
  }

  play(): void {
    // Silently does nothing before load(); callers rely on this.
    void this.element?.play();
    if (this.element) this.set("playing");
  }

  pause(): void {
    this.element?.pause();
    if (this.element) this.set("paused");
  }

  seek(seconds: number): void {
    if (this.element) this.element.currentTime = seconds;
  }

  setVolume(volume: number): void {
    if (this.element) this.element.volume = volume;
  }

  dispose(): void {
    this.element?.pause();
    this.element = null;
    this.listeners = [];
    this.set("idle");
  }

  onStateChange(listener: Listener): void {
    this.listeners.push(listener);
  }

  private set(state: EngineState): void {
    this.state = state;
    for (const listener of this.listeners) listener(state);
  }
}
