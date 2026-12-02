// jarpack copies the original archive, replacing and aligning selected DEX entries.
package main

import (
	"archive/zip"
	"bytes"
	"crypto/sha1"
	"encoding/binary"
	"fmt"
	"hash/adler32"
	"hash/crc32"
	"io"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

type counter struct {
	io.Writer
	offset int64
}

func (c *counter) Write(p []byte) (int, error) {
	n, e := c.Writer.Write(p)
	c.offset += int64(n)
	return n, e
}

func validDex(b []byte) bool {
	if len(b) < 112 || string(b[:4]) != "dex\n" || b[7] != 0 ||
		uint64(binary.LittleEndian.Uint32(b[32:36])) != uint64(len(b)) {
		return false
	}
	sig := sha1.Sum(b[32:])
	return bytes.Equal(sig[:], b[12:32]) && adler32.Checksum(b[12:]) == binary.LittleEndian.Uint32(b[8:12])
}

func pack(src, directory, dst string) error {
	source, err := zip.OpenReader(src)
	if err != nil {
		return err
	}
	defer source.Close()
	files, err := os.ReadDir(directory)
	if err != nil {
		return err
	}
	wanted := map[string]bool{}
	dexName := regexp.MustCompile(`^classes([2-9]|[1-9][0-9]+)?\.dex$`)
	for _, f := range files {
		if !f.Type().IsRegular() || !dexName.MatchString(f.Name()) {
			return fmt.Errorf("invalid entry %s", f.Name())
		}
		wanted[f.Name()] = true
	}
	out, err := os.Create(dst)
	if err != nil {
		return err
	}
	defer out.Close()
	pos := &counter{Writer: out}
	z := zip.NewWriter(pos)
	if err := z.SetComment(source.Comment); err != nil {
		return err
	}
	seen := map[string]bool{}
	for _, f := range source.File {
		h := f.FileHeader
		if seen[h.Name] || h.Flags&1 != 0 {
			return fmt.Errorf("duplicate or encrypted entry %s", h.Name)
		}
		seen[h.Name] = true
		h.Flags &^= 8 // Sizes and CRC are available from the central directory.
		data, err := f.OpenRaw()
		if err != nil {
			return err
		}
		if wanted[h.Name] {
			b, err := os.ReadFile(filepath.Join(directory, h.Name))
			if err != nil {
				return err
			}
			if !validDex(b) {
				return fmt.Errorf("invalid DEX: %s", h.Name)
			}
			h.Method = zip.Store
			h.CRC32 = crc32.ChecksumIEEE(b)
			h.UncompressedSize64, h.CompressedSize64 = uint64(len(b)), uint64(len(b))
			data = bytes.NewReader(b)
			delete(wanted, h.Name)
		}
		if err := z.Flush(); err != nil {
			return err
		}
		if h.Method == zip.Store && !strings.HasSuffix(h.Name, "/") {
			misalignment := (pos.offset + int64(30+len(h.Name)+len(h.Extra))) % 4
			if misalignment != 0 {
				padding := byte(4 - misalignment)
				h.Extra = append(h.Extra, 0x1e, 0xa1, padding, 0)
				h.Extra = append(h.Extra, make([]byte, padding)...)
			}
		}
		if len(h.Extra) > 65535 {
			return fmt.Errorf("oversize ZIP header: %s", h.Name)
		}
		writer, err := z.CreateRaw(&h)
		if err != nil {
			return err
		}
		if _, err = io.Copy(writer, data); err != nil {
			return err
		}
	}
	if len(wanted) != 0 {
		return fmt.Errorf("original DEX entry missing")
	}
	if err := z.Close(); err != nil {
		return err
	}
	if err := out.Sync(); err != nil {
		return err
	}
	result, err := zip.OpenReader(dst)
	if err != nil {
		return err
	}
	defer result.Close()
	for _, entry := range result.File {
		if entry.Method == zip.Store && !entry.FileInfo().IsDir() {
			offset, err := entry.DataOffset()
			if err != nil {
				return err
			}
			if offset%4 != 0 {
				return fmt.Errorf("unaligned ZIP entry: %s", entry.Name)
			}
		}
	}
	return nil
}

func main() {
	if len(os.Args) != 4 {
		os.Exit(2)
	}
	if err := pack(os.Args[1], os.Args[2], os.Args[3]); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
