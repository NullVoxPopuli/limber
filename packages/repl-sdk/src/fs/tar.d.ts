/**
 * The files of an npm tarball, by path inside the package.
 */
export function untar(gzipped: ArrayBuffer): Promise<Record<string, { text: string }>>;

/**
 * `untar` for packages with files that are not text, such as wasm.
 */
export function untarBytes(gzipped: ArrayBuffer): Promise<Map<string, Uint8Array<ArrayBuffer>>>;
