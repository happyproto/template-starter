export interface ParsedUri {
  did: string;
  collection: string;
  rkey: string;
}

export function parseUri(uri: string): ParsedUri | null {
  const match = /^at:\/\/([^/]+)\/([^/]+)\/([^/]+)$/.exec(uri);
  return match ? { did: match[1], collection: match[2], rkey: match[3] } : null;
}
