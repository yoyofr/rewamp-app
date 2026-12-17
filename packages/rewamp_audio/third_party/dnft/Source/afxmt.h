// rewamp: MFC synchronisation objects over the standard library.
#pragma once
#include <mutex>
class CCriticalSection {
public:
	BOOL Lock() { m_.lock(); return TRUE; }
	BOOL Lock(DWORD) { m_.lock(); return TRUE; }
	BOOL Unlock() { m_.unlock(); return TRUE; }
private:
	std::recursive_mutex m_;
};
typedef CCriticalSection CMutex;
class CSingleLock {
public:
	CSingleLock(CCriticalSection *c, BOOL lock = FALSE) : c_(c) { if (lock) Lock(); }
	~CSingleLock() { if (held_) c_->Unlock(); }
	BOOL Lock() { c_->Lock(); held_ = true; return TRUE; }
	BOOL Unlock() { c_->Unlock(); held_ = false; return TRUE; }
	BOOL IsLocked() const { return held_; }
private:
	CCriticalSection *c_; bool held_ = false;
};
