// Thu nhỏ và nén lại ảnh JPG/PNG tại chỗ (giữ nguyên tên file và định dạng, nên không phải sửa code).
// Chỉ ghi đè khi file mới nhỏ hơn ít nhất 10%.
//
// Cách dùng (tại thư mục chaugiangfood/):
//   npm run optimize:images              -> nén các thư mục mặc định
//   npm run optimize:images -- --dry-run -> chỉ báo cáo, không ghi file
//   npm run optimize:images -- --backup D:/cgf-image-backup  -> sao lưu bản gốc trước khi ghi
//   node scripts/optimize-images.mjs <thư mục> ...           -> nén thư mục tùy chọn
import { readdir, readFile, writeFile, mkdir, stat } from 'node:fs/promises'
import path from 'node:path'
import sharp from 'sharp'

const MAX_JPEG_EDGE = 2400 // ảnh banner full màn hình, đủ nét trên màn hình 2K
const MAX_PNG_EDGE = 1600 // ảnh sản phẩm nền trong suốt
const JPEG_QUALITY = 80
const MIN_SAVING = 0.1

const args = process.argv.slice(2)
const dryRun = args.includes('--dry-run')
const backupIndex = args.indexOf('--backup')
const backupRoot = backupIndex >= 0 ? path.resolve(args[backupIndex + 1]) : null
const dirs = args.filter((a, i) => !a.startsWith('--') && i !== backupIndex + 1)
const projectRoot = path.resolve(import.meta.dirname, '..')
const targets = dirs.length
  ? dirs.map((d) => path.resolve(d))
  : [
      path.join(projectRoot, 'src/assets'),
      path.join(projectRoot, 'public'),
      path.join(projectRoot, '../chaugiangfoodbackend/src/main/resources/static/uploads'),
    ]

async function* walk(dir) {
  for (const entry of await readdir(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name)
    if (entry.isDirectory()) yield* walk(full)
    else if (/\.(jpe?g|png)$/i.test(entry.name)) yield full
  }
}

async function optimize(file) {
  const input = await readFile(file)
  const image = sharp(input, { failOn: 'none' }).rotate()
  const meta = await image.metadata()
  const isPng = meta.format === 'png'
  const maxEdge = isPng ? MAX_PNG_EDGE : MAX_JPEG_EDGE
  let pipeline = image.resize({ width: maxEdge, height: maxEdge, fit: 'inside', withoutEnlargement: true })
  pipeline = isPng
    ? pipeline.png({ compressionLevel: 9, adaptiveFiltering: true, effort: 10 })
    : pipeline.jpeg({ quality: JPEG_QUALITY, mozjpeg: true, progressive: true })
  const output = await pipeline.toBuffer()
  return { before: input.length, after: output.length, output, input }
}

let totalBefore = 0
let totalAfter = 0
let changed = 0
for (const dir of targets) {
  try {
    await stat(dir)
  } catch {
    continue
  }
  for await (const file of walk(dir)) {
    try {
      const { before, after, output, input } = await optimize(file)
      totalBefore += before
      if (after < before * (1 - MIN_SAVING)) {
        totalAfter += after
        changed++
        console.log(`${(before / 1048576).toFixed(1)}MB -> ${(after / 1048576).toFixed(2)}MB  ${path.relative(projectRoot, file)}`)
        if (!dryRun) {
          if (backupRoot) {
            const backupFile = path.join(backupRoot, path.relative(path.dirname(projectRoot), file))
            await mkdir(path.dirname(backupFile), { recursive: true })
            await writeFile(backupFile, input)
          }
          await writeFile(file, output)
        }
      } else {
        totalAfter += before
      }
    } catch (error) {
      console.warn(`Bỏ qua ${file}: ${error.message}`)
    }
  }
}
console.log(
  `\n${dryRun ? '[dry-run] ' : ''}${changed} file nén lại; tổng ${(totalBefore / 1048576).toFixed(0)}MB -> ${(totalAfter / 1048576).toFixed(0)}MB`,
)
