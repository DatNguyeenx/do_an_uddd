// Kiểm thử firestore.rules bằng Firestore Emulator.
// Chạy từ thư mục gốc dự án:
//   cd test/rules && npm install && cd ../..
//   firebase emulators:exec --only firestore "cd test/rules && npm test"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  arrayRemove,
  arrayUnion,
  deleteDoc,
  doc,
  getDoc,
  increment,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

let env;

const users = {
  admin: { name: 'Admin', email: 'admin@vietdi.vn', role: 'admin', status: 'active' },
  lan: { name: 'Lan', email: 'lan@vietdi.vn', role: 'user', status: 'active' },
  binh: { name: 'Bình', email: 'binh@vietdi.vn', role: 'user', status: 'active' },
  khoa: { name: 'Khoá', email: 'khoa@vietdi.vn', role: 'user', status: 'locked' },
};

const db = (uid) =>
  uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'viet-di-rules-test',
    firestore: { rules: readFileSync('../../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const f = ctx.firestore();
    for (const [uid, data] of Object.entries(users)) {
      await setDoc(doc(f, 'users', uid), data);
    }
    await setDoc(doc(f, 'destinations', '1'), { name: 'Vịnh Hạ Long', isHidden: false });
    await setDoc(doc(f, 'posts', '1'), {
      title: 'Cẩm nang', isCommunity: false, status: 'published', likeCount: 0, likedBy: [],
    });
    await setDoc(doc(f, 'posts', 'c1'), {
      title: 'Bài của Lan', isCommunity: true, authorId: 'lan', status: 'published',
      likeCount: 0, likedBy: [],
    });
    await setDoc(doc(f, 'comments', 'k1'), {
      postId: '1', authorId: 'lan', author: 'Lan', content: 'Hay', likeCount: 0, likedBy: [],
    });
  });
});

describe('khách', () => {
  it('đọc được nội dung công khai', async () => {
    await assertSucceeds(getDoc(doc(db(), 'destinations', '1')));
    await assertSucceeds(getDoc(doc(db(), 'posts', '1')));
  });
  it('không đọc được hồ sơ, không ghi được gì', async () => {
    await assertFails(getDoc(doc(db(), 'users', 'lan')));
    await assertFails(setDoc(doc(db(), 'reviews', '1_x'), { placeId: '1', stars: 5 }));
  });
});

describe('users', () => {
  it('đăng ký tạo hồ sơ thành viên, không tự làm admin', async () => {
    await assertSucceeds(setDoc(doc(db('moi'), 'users', 'moi'), {
      name: 'Mới', email: 'moi@vietdi.vn', role: 'user', status: 'active',
    }));
    await assertFails(setDoc(doc(db('moi2'), 'users', 'moi2'), {
      name: 'Gian', email: 'g@vietdi.vn', role: 'admin', status: 'active',
    }));
  });
  it('thành viên sửa tên, yêu thích nhưng không đổi vai trò/trạng thái', async () => {
    await assertSucceeds(updateDoc(doc(db('lan'), 'users', 'lan'), { name: 'Lan Anh' }));
    await assertSucceeds(updateDoc(doc(db('lan'), 'users', 'lan'), { favorites: arrayUnion('1') }));
    await assertFails(updateDoc(doc(db('lan'), 'users', 'lan'), { role: 'admin' }));
    await assertFails(updateDoc(doc(db('lan'), 'users', 'lan'), { status: 'locked' }));
    await assertFails(getDoc(doc(db('lan'), 'users', 'binh')));
  });
  it('admin xem và khoá thành viên, không khoá được admin', async () => {
    await assertSucceeds(getDoc(doc(db('admin'), 'users', 'lan')));
    await assertSucceeds(updateDoc(doc(db('admin'), 'users', 'lan'), { status: 'locked' }));
    await assertFails(updateDoc(doc(db('admin'), 'users', 'binh'), { name: 'Đổi tên hộ' }));
    await assertFails(updateDoc(doc(db('admin'), 'users', 'admin'), { status: 'locked' }));
  });
  it('tài khoản bị khoá đọc được hồ sơ mình nhưng không ghi được', async () => {
    await assertSucceeds(getDoc(doc(db('khoa'), 'users', 'khoa')));
    await assertFails(updateDoc(doc(db('khoa'), 'users', 'khoa'), { name: 'X' }));
  });
});

describe('địa danh', () => {
  it('chỉ admin được thêm/sửa/xoá', async () => {
    await assertFails(setDoc(doc(db('lan'), 'destinations', '2'), { name: 'Đà Lạt' }));
    await assertSucceeds(setDoc(doc(db('admin'), 'destinations', '2'), { name: 'Đà Lạt' }));
    await assertSucceeds(deleteDoc(doc(db('admin'), 'destinations', '2')));
  });
  it('trường v2: id tỉnh/loại hình là chuỗi, imageCredits là danh sách', async () => {
    const ref = doc(db('admin'), 'destinations', '3');
    await assertSucceeds(setDoc(ref, {
      name: 'Hội An', provinceId: 'da-nang', categoryId: 'van-hoa',
      location: 'Đà Nẵng', category: 'Văn hóa', sourceUrl: null,
      imageCredits: [{ url: 'u', author: 'A', license: 'CC BY-SA 4.0', sourceUrl: 's' }],
    }));
    await assertFails(updateDoc(ref, { provinceId: 5 }));
    await assertFails(updateDoc(ref, { imageCredits: 'không phải list' }));
    await assertSucceeds(updateDoc(ref, { categoryId: null, updatedAt: new Date() }));
  });
});

describe('đánh giá', () => {
  const review = (uid, stars = 5) => ({
    placeId: '1', authorId: uid, author: uid, stars, content: 'Đẹp', isHidden: false,
  });
  it('id phải là {placeId}_{uid} và số sao 1–5', async () => {
    await assertSucceeds(setDoc(doc(db('lan'), 'reviews', '1_lan'), review('lan')));
    await assertFails(setDoc(doc(db('lan'), 'reviews', 'tu-dat-id'), review('lan')));
    await assertFails(setDoc(doc(db('binh'), 'reviews', '1_binh'), review('binh', 9)));
    await assertFails(setDoc(doc(db('binh'), 'reviews', '1_lan'), review('lan')));
  });
  it('tác giả sửa nội dung, không tự bỏ ẩn; admin ẩn và xoá', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'reviews', '1_lan'), review('lan')));
    await assertSucceeds(updateDoc(doc(db('lan'), 'reviews', '1_lan'), { stars: 3, content: 'Đông' }));
    await assertSucceeds(updateDoc(doc(db('lan'), 'reviews', '1_lan'), {
      content: 'Sửa lại', updatedAt: new Date(),
    }));
    await assertFails(updateDoc(doc(db('lan'), 'reviews', '1_lan'), { isHidden: true }));
    await assertFails(updateDoc(doc(db('binh'), 'reviews', '1_lan'), { stars: 1 }));
    await assertSucceeds(updateDoc(doc(db('admin'), 'reviews', '1_lan'), { isHidden: true }));
    await assertSucceeds(deleteDoc(doc(db('admin'), 'reviews', '1_lan')));
  });
  it('ảnh: tối đa 3 ảnh khi tạo và khi sửa, tác giả thêm bớt được', async () => {
    const ref = (uid) => doc(db(uid), 'reviews', '1_lan');
    await assertFails(setDoc(ref('lan'), { ...review('lan'), photos: ['a', 'b', 'c', 'd'] }));
    await assertFails(setDoc(ref('lan'), { ...review('lan'), photos: 'a' }));
    await assertSucceeds(setDoc(ref('lan'), { ...review('lan'), photos: ['a', 'b'] }));
    await assertSucceeds(updateDoc(ref('lan'), { photos: ['a', 'b', 'c'] }));
    await assertSucceeds(updateDoc(ref('lan'), { photos: [] }));
    await assertFails(updateDoc(ref('lan'), { photos: ['a', 'b', 'c', 'd'] }));
    await assertFails(updateDoc(ref('binh'), { photos: ['x'] }));
    await assertSucceeds(setDoc(doc(db('binh'), 'reviews', '1_binh'), review('binh')));
  });
  it('tài khoản bị khoá không đánh giá được', async () => {
    await assertFails(setDoc(doc(db('khoa'), 'reviews', '1_khoa'), review('khoa')));
  });
});

describe('bài viết', () => {
  it('thành viên đăng bài cộng đồng của mình, không đăng bài cẩm nang', async () => {
    await assertSucceeds(setDoc(doc(db('binh'), 'posts', 'c2'), {
      title: 'Hỏi', isCommunity: true, authorId: 'binh', status: 'published',
      likeCount: 0, likedBy: [], bookmarkedBy: [], createdAt: new Date(), updatedAt: new Date(),
    }));
    await assertFails(setDoc(doc(db('binh'), 'posts', 'a2'), {
      title: 'Cẩm nang giả', isCommunity: false, authorId: 'binh', status: 'published',
    }));
  });
  it('bài mới phải bắt đầu 0 lượt thích và có createdAt', async () => {
    const post = (extra) => ({
      title: 'Hỏi', isCommunity: true, authorId: 'binh', status: 'published',
      likeCount: 0, likedBy: [], createdAt: new Date(), ...extra,
    });
    await assertFails(setDoc(doc(db('binh'), 'posts', 'c3'), post({ likeCount: 124 })));
    await assertFails(setDoc(doc(db('binh'), 'posts', 'c4'), post({ likedBy: ['lan'], likeCount: 1 })));
    await assertFails(setDoc(doc(db('binh'), 'posts', 'c5'), post({ createdAt: '05/09/2026' })));
    await assertFails(setDoc(doc(db('binh'), 'posts', 'c6'), post({ status: 'Đã xuất bản' })));
  });
  it('tác giả sửa bài cộng đồng kèm updatedAt', async () => {
    await assertSucceeds(updateDoc(doc(db('lan'), 'posts', 'c1'), {
      content: 'Sửa', updatedAt: new Date(),
    }));
    await assertFails(updateDoc(doc(db('lan'), 'posts', 'c1'), { createdAt: new Date() }));
  });
  it('admin chỉ ghi mã trạng thái', async () => {
    await assertSucceeds(updateDoc(doc(db('admin'), 'posts', '1'), { status: 'draft' }));
    await assertFails(updateDoc(doc(db('admin'), 'posts', '1'), { status: 'Bản nháp' }));
  });
  it('chỉ tác giả hoặc admin xoá bài cộng đồng', async () => {
    await assertFails(deleteDoc(doc(db('binh'), 'posts', 'c1')));
    await assertSucceeds(deleteDoc(doc(db('lan'), 'posts', 'c1')));
  });
  it('thích bài: likeCount phải bằng số người trong likedBy', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), 'posts', '1'), { likeCount: 124 }));
    await assertFails(updateDoc(doc(db('binh'), 'posts', '1'), {
      likedBy: arrayUnion('binh'), likeCount: increment(1),
    }), 'bài còn số lượt thích lệch thì không thích được cho tới khi chuyển dữ liệu');
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', '1'), {
      likedBy: arrayUnion('binh'), likeCount: 1,
    }));
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', '1'), {
      likedBy: arrayRemove('binh'), likeCount: increment(-1),
    }));
    await assertFails(updateDoc(doc(db('binh'), 'posts', '1'), {
      likedBy: arrayRemove('binh'), likeCount: increment(-1),
    }));
  });
  it('thích bài: chỉ thêm chính mình và đếm +1', async () => {
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', '1'), {
      likedBy: arrayUnion('binh'), likeCount: increment(1),
    }));
    await assertFails(updateDoc(doc(db('binh'), 'posts', '1'), {
      likedBy: arrayUnion('lan'), likeCount: increment(1),
    }));
    await assertFails(updateDoc(doc(db('binh'), 'posts', '1'), { likeCount: increment(100) }));
    await assertFails(updateDoc(doc(db('binh'), 'posts', '1'), { status: 'hidden' }));
  });
  it('thích và lưu bài cộng đồng của người khác, lưu bài cẩm nang', async () => {
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', 'c1'), {
      likedBy: arrayUnion('binh'), likeCount: increment(1),
    }));
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', 'c1'), {
      bookmarkedBy: arrayUnion('binh'),
    }));
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', '1'), {
      bookmarkedBy: arrayUnion('binh'),
    }));
    await assertSucceeds(updateDoc(doc(db('binh'), 'posts', '1'), {
      bookmarkedBy: arrayRemove('binh'),
    }));
    await assertFails(updateDoc(doc(db('binh'), 'posts', '1'), {
      bookmarkedBy: arrayUnion('lan'),
    }));
  });
  it('admin ẩn bài cộng đồng', async () => {
    await assertSucceeds(updateDoc(doc(db('admin'), 'posts', 'c1'), { status: 'hidden' }));
  });
});

describe('bình luận', () => {
  it('đăng bình luận đứng tên mình, xoá của mình', async () => {
    await assertSucceeds(setDoc(doc(db('binh'), 'comments', 'k2'), {
      postId: '1', authorId: 'binh', author: 'Bình', content: 'Cảm ơn', likeCount: 0, likedBy: [],
      createdAt: new Date(), updatedAt: new Date(),
    }));
    await assertFails(setDoc(doc(db('binh'), 'comments', 'k4'), {
      postId: '1', authorId: 'binh', author: 'Bình', content: 'Thiếu ngày', likeCount: 0, likedBy: [],
    }));
    await assertFails(setDoc(doc(db('binh'), 'comments', 'k5'), {
      postId: '1', authorId: 'binh', author: 'Bình', content: 'Tự cho 9 tim', likeCount: 9,
      likedBy: [], createdAt: new Date(),
    }));
    await assertFails(setDoc(doc(db('binh'), 'comments', 'k3'), {
      postId: '1', authorId: 'lan', author: 'Lan', content: 'Mạo danh',
    }));
    await assertFails(deleteDoc(doc(db('binh'), 'comments', 'k1')));
    await assertSucceeds(deleteDoc(doc(db('lan'), 'comments', 'k1')));
  });
  it('thích bình luận của người khác', async () => {
    await assertSucceeds(updateDoc(doc(db('binh'), 'comments', 'k1'), {
      likedBy: arrayUnion('binh'), likeCount: increment(1),
    }));
    await assertFails(updateDoc(doc(db('lan'), 'comments', 'k1'), {
      likedBy: arrayUnion('lan'), likeCount: increment(2),
    }));
  });
  it('tác giả sửa bình luận kèm updatedAt', async () => {
    await assertSucceeds(updateDoc(doc(db('lan'), 'comments', 'k1'), {
      content: 'Hay quá', updatedAt: new Date(),
    }));
    await assertFails(updateDoc(doc(db('lan'), 'comments', 'k1'), { likeCount: 5 }));
  });
});

describe('check-in', () => {
  it('chỉ chủ tài khoản đọc/ghi', async () => {
    await assertSucceeds(setDoc(doc(db('lan'), 'users/lan/checkins', 'x'), { placeId: '1' }));
    await assertFails(getDoc(doc(db('binh'), 'users/lan/checkins', 'x')));
    await assertFails(setDoc(doc(db('binh'), 'users/lan/checkins', 'y'), { placeId: '1' }));
  });
});

describe('thông báo', () => {
  const like = (actorId, extra = {}) => ({
    type: 'post_like', actorId, actorName: 'Bình', targetType: 'post', targetId: 'c1',
    message: 'Bài của Lan', read: false, createdAt: new Date(), ...extra,
  });
  const path = 'users/lan/notifications';

  it('thành viên tạo thông báo đứng tên mình cho người khác', async () => {
    await assertSucceeds(setDoc(doc(db('binh'), path, 'n1'), like('binh')));
    await assertFails(setDoc(doc(db('binh'), path, 'n2'), like('lan')));
    await assertFails(setDoc(doc(db('lan'), path, 'n3'), like('lan')));
    await assertFails(setDoc(doc(db('binh'), path, 'n4'), like('binh', { read: true })));
    await assertFails(setDoc(doc(db('binh'), path, 'n5'), like('binh', { type: 'spam' })));
    await assertFails(setDoc(doc(db(), path, 'n6'), like('binh')));
  });

  it('không ghi đè thông báo đã có', async () => {
    await assertSucceeds(setDoc(doc(db('binh'), path, 'n1'), like('binh')));
    await assertFails(setDoc(doc(db('binh'), path, 'n1'), like('binh')));
  });

  it('chỉ admin tạo content_hidden', async () => {
    const hidden = (actorId) => like(actorId, { type: 'content_hidden' });
    await assertFails(setDoc(doc(db('binh'), path, 'h1'), hidden('binh')));
    await assertSucceeds(setDoc(doc(db('admin'), path, 'h2'), hidden('admin')));
  });

  it('tài khoản bị khoá không tạo được thông báo', async () => {
    await assertFails(setDoc(doc(db('khoa'), path, 'k1'), like('khoa')));
    await assertFails(setDoc(doc(db('khoa'), path, 'k2'), like('khoa', { type: 'content_hidden' })));
  });

  it('chủ tài khoản đọc, chỉ đổi read, xoá; người khác không đọc được', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), path, 'n1'), like('binh')));
    await assertSucceeds(getDoc(doc(db('lan'), path, 'n1')));
    await assertFails(getDoc(doc(db('binh'), path, 'n1')));
    await assertFails(getDoc(doc(db('admin'), path, 'n1')));
    await assertSucceeds(updateDoc(doc(db('lan'), path, 'n1'), { read: true }));
    await assertFails(updateDoc(doc(db('lan'), path, 'n1'), { message: 'sửa' }));
    await assertFails(updateDoc(doc(db('binh'), path, 'n1'), { read: false }));
    await assertFails(deleteDoc(doc(db('binh'), path, 'n1')));
    await assertSucceeds(deleteDoc(doc(db('lan'), path, 'n1')));
  });
});
